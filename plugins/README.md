# The list

One file for each plugin in the store, named by its id: `plugins/<id>.json`.

```json
{
  "id": "github-issues",
  "repo": "someone/otium-github-issues",
  "version": "0.2.0",
  "commit": "4f2a9c1e…"
}
```

- **`id`** is the plugin's for good: lowercase words joined by `-`, never changed.
  It names the folder the plugin is installed in, and its settings, secrets and switch in Otium. The first entry to take an id has it.
- **`repo`** is the plugin's repository on GitHub, as `owner/name`.
- **`version`** is the release: the tag `v<version>`, as `v0.2.0`.
- **`commit`** is the full commit that tag points to, copied from the release's page.
  A tag can be moved and a commit cannot, so the checks refuse an entry whose tag names another commit.

Nothing else is written here, and no hash: the checks read the plugin's name, icon, images, hosts and programs from its own `plugin.json` at that commit,
which names this same repository, and the archive's hash is worked out when it is built.
