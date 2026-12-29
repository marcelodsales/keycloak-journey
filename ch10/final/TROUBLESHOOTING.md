# Theme Troubleshooting

Common errors when configuring custom themes:

- The directory `themes/<name>/login/` does not contain `theme.properties`. Keycloak ignores the theme.
- The `parent` property points to a theme that does not exist. Keycloak logs an error: `Failed to find theme mediterranean`.
- The `theme.properties` file has an encoding other than UTF-8. Accented characters in message bundles appear as `?` or `ï¿½`.
- The `styles` property omits `css/styles.css`. The theme loses all PatternFly styles and renders raw HTML.

If the theme does not appear in the *Realm settings* > *Themes* dropdown, check the Keycloak logs. In `start-dev` mode, the log shows information about each theme detected at startup. If the name does not appear, the problem is in the directory structure or the JAR descriptor.
