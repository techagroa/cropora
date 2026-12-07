# Team & Contributors

Welcome to our project team!

## How We Work

1. **Branches:** Make a new branch for each task.
2. **Commits:** Use short, clear messages.
3. **Pull requests:** Review each other's changes before merging.

## Set up Firebase

The app uses Firebase to sign in users. First, install Flutter and Node.js
(which includes npm). Then run:

```shell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
```

Open the `frontend/` folder. Create `.env` from `.env.example`, fill in the
Firebase client configuration from your Firebase project, and generate the
Flutter options file:

```shell
cp .env.example .env
dart scripts/generate_firebase_options.dart
flutter pub get
flutter run -d chrome
```

To use Android or iOS, connect a phone or start a simulator. The Firebase
project must include an app for that platform.

In Firebase Console, turn on **Authentication → Sign-in method → Email/Password**.

The generated `lib/firebase_options.dart`, `lib/app_config.dart`, and `.env`
are not included in Git. Each developer must create their own `.env` and
generate the options files. Run the generator again after changing `.env`.
Extra setup is needed to run the app on desktop.

### Netlify builds

Set the `FIREBASE_*` variables from `frontend/.env.example` and
`PLANT_DISEASE_API_URL` in Netlify's environment settings. The build generates
`firebase_options.dart` and `app_config.dart` before compiling; it does not
publish `.env` as a web asset. Client configuration is bundled into the app and
visible to users, so these variables do not make it secret. Never put
service-account credentials or private keys in the frontend or its environment.

## Keep Firebase safe

The Firebase API key used by the app is public. People can see it in the app.
Putting it in a `.env` file or hiding its name does not make it private.

Do not put private keys, service account files, or server passwords in the app
or Git.

Use Firebase and Google Cloud Console to:

* Limit each API key to the APIs and app addresses that need it. Test the app
  after changing these limits.
* Turn on only the sign-in methods the app uses. Check which web addresses can
  use sign-in.
* Set up App Check. Test it before turning on enforcement.
* Set database rules before using Firestore or Storage. Rules control who can
  read and change data. Make sure users can only access the data they should.

If a private key or password is shared by mistake, replace it. Deleting the
file alone does not remove it from Git history.
