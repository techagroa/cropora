import json
import os
from collections.abc import AsyncGenerator, Callable
from contextlib import asynccontextmanager
from io import BytesIO
from pathlib import Path

import numpy as np
from dotenv import load_dotenv
from fastapi import FastAPI, File, HTTPException, Request, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image, ImageOps
from starlette.concurrency import run_in_threadpool

BACKEND_DIR = Path(__file__).resolve().parent
MODEL_PATH = BACKEND_DIR / "model" / "plant_disease_classifier.keras"
CLASS_NAMES_PATH = BACKEND_DIR / "class_names.json"
IMAGE_SIZE = 128
MAX_UPLOAD_BYTES = 10 * 1024 * 1024
MAX_IMAGE_PIXELS = 25_000_000

load_dotenv(BACKEND_DIR / ".env")

with CLASS_NAMES_PATH.open(encoding="utf-8") as class_names_file:
    class_names_data = json.load(class_names_file)

if not isinstance(class_names_data, list) or not all(
    isinstance(class_name, str) for class_name in class_names_data
):
    raise RuntimeError(f"Invalid class names in {CLASS_NAMES_PATH}.")

CLASS_NAMES = tuple(class_names_data)


class InvalidImageError(ValueError):
    pass


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncGenerator[None, None]:
    import tensorflow as tf

    if not MODEL_PATH.is_file():
        raise RuntimeError(f"CNN model file not found: {MODEL_PATH}")

    model = tf.keras.models.load_model(MODEL_PATH, compile=False)
    if model.input_shape != (None, IMAGE_SIZE, IMAGE_SIZE, 3):
        raise RuntimeError(
            f"Expected model input (None, {IMAGE_SIZE}, {IMAGE_SIZE}, 3), "
            f"got {model.input_shape}."
        )
    if model.output_shape != (None, len(CLASS_NAMES)):
        raise RuntimeError(
            f"Model output shape {model.output_shape} does not match "
            f"{len(CLASS_NAMES)} class names."
        )

    app.state.classifier = model
    yield


frontend_urls = [
    url.strip() for url in os.getenv("FRONTEND_URLS", "").split(",") if url.strip()
]

app = FastAPI(lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=frontend_urls,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


def _predict_image(
    model: Callable[..., object],
    image_bytes: bytes,
) -> dict[str, object]:
    try:
        with Image.open(BytesIO(image_bytes)) as source_image:
            if source_image.width * source_image.height > MAX_IMAGE_PIXELS:
                raise InvalidImageError(
                    f"Image dimensions must not exceed {MAX_IMAGE_PIXELS} pixels."
                )
            image = ImageOps.exif_transpose(source_image).convert("RGB")
            image = image.resize((IMAGE_SIZE, IMAGE_SIZE))
    except (OSError, Image.DecompressionBombError) as error:
        raise InvalidImageError("Upload a valid image file.") from error

    image_array = np.asarray(image, dtype=np.float32)
    batch = np.expand_dims(image_array, axis=0)
    predictions = model(batch, training=False)
    scores = np.asarray(predictions)[0]

    if scores.shape != (len(CLASS_NAMES),) or not np.isfinite(scores).all():
        raise RuntimeError("The classifier returned invalid prediction scores.")

    class_index = int(np.argmax(scores))
    return {
        "success": True,
        "disease": CLASS_NAMES[class_index],
        "confidence": round(float(scores[class_index]) * 100, 2),
        "class_index": class_index,
    }


@app.get("/")
def home() -> dict[str, str]:
    return {"message": "Plant disease classifier API is running"}


@app.post("/api/predict")
async def predict(
    request: Request,
    file: UploadFile = File(...),
) -> dict[str, object]:
    if file.size is not None and file.size > MAX_UPLOAD_BYTES:
        raise HTTPException(
            status_code=413,
            detail=f"Image must be no larger than {MAX_UPLOAD_BYTES // (1024 * 1024)} MB.",
        )

    try:
        image_bytes = await file.read(MAX_UPLOAD_BYTES + 1)
    finally:
        await file.close()

    if len(image_bytes) > MAX_UPLOAD_BYTES:
        raise HTTPException(
            status_code=413,
            detail=f"Image must be no larger than {MAX_UPLOAD_BYTES // (1024 * 1024)} MB.",
        )
    if not image_bytes:
        raise HTTPException(status_code=400, detail="Uploaded image is empty.")

    try:
        return await run_in_threadpool(
            _predict_image,
            request.app.state.classifier,
            image_bytes,
        )
    except InvalidImageError as error:
        raise HTTPException(status_code=400, detail=str(error)) from error
