# The list

One file for each plugin in the store, named by its id: `plugins/<id>.json`.

```json
{
  "id": "github-issues",
  "repo": "someone/otium-github-issues",
  "version": "0.2.0",
  "commit": "4f2a9c1e…",
  "sha256": "…"
}
```

- **`id`** is the plugin's for good: lowercase words joined by `-`, never changed.
  It names the folder the plugin is installed in, and its settings, secrets and switch in Otium. The first entry to take an id has it.
- **`repo`** is the plugin's repository on GitHub, as `owner/name`.
- **`version`** is the release, as its tag names it.
- **`commit`** is the full commit the tag points to, and **`sha256`** the hash of the plugin's folder at that commit.

Nothing else is written here: the checks read the plugin's name, icon, images, hosts and programs from its own `plugin.json` at that commit.
