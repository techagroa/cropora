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

Open the `frontend/` folder, then run:

```shell
flutterfire configure --project=techagroa-cropora --platforms=web,android,ios
flutter pub get
flutter run -d chrome
```

To use Android or iOS, connect a phone or start a simulator. The Firebase
project must include an app for that platform.

In Firebase Console, turn on **Authentication → Sign-in method → Email/Password**.

The setup command creates Firebase config files on your computer. Git does not
include these files, so each developer must run the setup. Extra setup is needed
to run the app on desktop.

### Netlify builds

For Netlify, set the `FIREBASE_OPTIONS` environment variable to the contents of
the generated `frontend/lib/firebase_options.dart` file. The Netlify build
script writes it into place without printing its value, then builds the web
app. Do not include private keys or service-account credentials: Firebase web
configuration is bundled into the client app and is visible to users.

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
