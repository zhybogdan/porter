# Porter mobile

The app for residents and technicians, on Android and in the browser.

## Run it

Start the API first (see the root README). The app has no default API address:
without `API_URL` it stops at launch and says so.

On an Android emulator, where `10.0.2.2` is the computer it runs on:

```sh
flutter run --dart-define=API_URL=http://10.0.2.2:3000
```

In Chrome, through the proxy in `web_dev_config.yaml`:

```sh
flutter run -d chrome --dart-define=API_URL=http://localhost:8090/api
```

Sign in as the demo resident or technician from the root README. A manager
only gets a pointer to the web console.

The Flutter version is pinned in `.fvmrc` at the root of the repository.
