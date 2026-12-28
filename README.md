# Conecta-te

Android app that connects people in Porto with volunteering, community events, projects and donation campaigns run by local institutions.

It was our final project in secondary school (2026), made by a team of three. The interface and the code comments are in Portuguese.

[Watch the demo video](https://drive.google.com/file/d/176qvYfVHyYWu44LYTV1J9U5a_GsQezs6/view)

## What it does

- **People** find activities in a list or on a map, take part, earn points and exchange them for rewards.
- **Institutions** publish their own activities and approve who took part.
- **Administrators** review content, reports and rewards in a web panel.
- Login with email or Google, email verification, push notifications and dark mode.

## Install

On an Android phone (Android 7 or later), download the APK from the Releases page and open it. Android asks you to allow installing from your browser.

## Built with

| Part | Technologies |
|---|---|
| App | Flutter, Dart, Provider, OpenStreetMap |
| API and admin panel | PHP, MySQL / MariaDB |
| Services | Firebase Authentication, Firebase Cloud Messaging, Brevo (email) |

## Structure

```
app/          Flutter app
api/          REST API, one PHP file per endpoint
api/admin/    Admin panel
api/docs/     Database documentation (in Portuguese)
```

## Run it locally

You need Flutter, PHP 8, Composer, MySQL or MariaDB, and your own Firebase project.

**API**

1. Create the database from the tables described in `api/docs/base_de_dados.md`.
2. In `api/`, run `composer install`.
3. Copy `config.local.example.php` to `config.local.php` and fill in your values.
4. Set your Firebase project id in `google_token.php` and `notification_helper.php`.

**App**

1. In `app/`, run `flutterfire configure` to create your Firebase files.
2. Set your Google web client id in `lib/services/auth_service.dart`.
3. Run `flutter run --dart-define=API_URL=http://YOUR_IP/conecta-te/api`.

**My part** (Ana Teixeira): the PHP API, the MySQL database, the web admin panel and most of the app's features in Flutter.

## Team

Ana Teixeira, Isis Joaquim and Núria Barbosa.
