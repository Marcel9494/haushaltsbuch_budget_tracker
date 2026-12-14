/// Deep Link, über den Supabase nach dem Klick auf den Passwort-Reset-Link zurück in die App leitet.
///
/// Muss mit dem Intent-Filter in der AndroidManifest.xml und den Redirect URLs in Supabase übereinstimmen.
const String passwordResetRedirectUrl = 'haushaltsbuch://password-reset-callback';
