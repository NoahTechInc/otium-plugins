# Otium plugins

The list of plugins in [Otium](https://otiumapp.dev/)'s store, and Otium's own plugins.

Otium is a fast, native platform for your work: notes, and the specs, plans and reports they turn into, each a plain Markdown file.
Plugins bring the rest of your work into it: a service's issues, a repository's branches, commands and views of your own.
A plugin is a folder of Lua, and runs on every platform Otium does.

> The store is being built.
> The list opens to other authors once the checks below run here; until then, a plugin is installed by copying its folder into Otium's `plugins/` folder.

## What this repository is

- **The list.** `plugins/` holds one small file for each plugin in the store: which repository, which commit, and its hash.
  Settings > Plugins > Browse in the app, and the plugins page on the website, show what is listed here and nothing else.
- **Pointers, not code.** A plugin's code stays in its author's repository, with its issues and its history.
  A release is pinned by its commit and its hash, so a tag moved later, or an account taken over, cannot change what users install.
- **Otium's own plugins.** `official/` holds the plugins Otium makes, listed like any other.

## A plugin

A folder with `init.lua` and `plugin.json`:

```json
{
  "name": "GitHub Issues",
  "author": "someone",
  "description": "List a repository's issues and link one in the note.",
  "repository": "https://github.com/someone/otium-github-issues",
  "icon": "list",
  "images": ["images/view.png", "images/reply.gif"],
  "otium": 1,
  "hosts": ["api.github.com", "github.com"]
}
```

- **`name`, `author`, `description`, `icon` and `images`** are what the store shows.
  `icon` is a name from Otium's icon set, or an `icon.png` beside `plugin.json`; images are PNG, JPEG or GIF.
- **`repository`** is where the code and its issues are.
- **`otium`** is the version of the plugin API the plugin needs.
- **`hosts`** and **`programs`** are what the plugin may reach: a host on the network, a program on the Mac.
  The store shows them before Install, and a plugin reaches nothing it did not name.
  A plugin that runs programs runs on the Mac's Direct build only.

What a plugin cannot do, on purpose:

- **Need another plugin.** A plugin's `require` reaches its own folder only. Code shared between plugins is copied into each.
- **Load packages from outside.** Only the plugin's own pure-Lua files load: no LuaRocks, no C modules.

## Getting into the list

1. Tag a release in your plugin's repository.
2. Open a pull request here that adds `plugins/<id>.json` (see [`plugins/`](plugins/README.md)).
   `otium plugin publish` will open it for you once it ships.
3. The checks run on that commit, and someone at Otium reads a plugin's first release before it is merged.
4. Once merged, the store offers it, from an archive the checks built: everyone gets the same bytes.

An update merges on green checks alone, unless it asks for a new host or a new program, which is read again.
A plugin found harmful, or broken by a change to the API, is marked here, and Otium switches it off and says why.

## What is checked

| Check | What |
| --- | --- |
| Lint | the id, `plugin.json`, no file but Lua, JSON, Markdown and the images `plugin.json` names, a size limit for each |
| Load | the plugin loads in Otium's sandbox, within the load limit, with no error |
| Tests | the plugin's own tests, with the network and programs answered from recorded files |
| Benchmark | its load and its commands on a vault of 10,000 notes, within Otium's budgets |
| Platforms | the same runs on macOS, Linux and the web |

`otium plugin check` runs the same checks on your machine before you publish.

## Licence

This list and Otium's own plugins are under the [Apache 2.0](LICENSE) licence.
Every other plugin keeps its own licence, in its own repository.
