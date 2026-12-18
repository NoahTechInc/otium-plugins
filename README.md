# Otium plugins

The list of plugins in [Otium](https://otiumapp.dev/)'s store, served at <https://noahtechinc.github.io/otium-plugins/>.

Otium is a fast, native platform for your work: notes, and the specs, plans and reports they turn into, each a plain Markdown file.
Plugins bring the rest of your work into it: a service's issues, a repository's branches, commands and views of your own.
A plugin is a folder of Lua, and runs on every platform Otium does.

## In the list

| Plugin | Version | What it does |
| --- | --- | --- |
| [GitHub](https://github.com/NoahTechInc/otium-github) | 0.1.0 | Keeps a vault's notes in a GitHub repository and works with its issues: syncs on its own, shows what changed, turns a note into an issue. |
| [Nord](https://github.com/NoahTechInc/otium-nord) | 0.1.0 | Nord's arctic, north-bluish colours as a theme, dark and light. |

## Install a plugin

On Otium's Direct build, run **Install Plugin…** from ⌘K and type the plugin's repository, as `NoahTechInc/otium-github`, or type `:install-plugin NoahTechInc/otium-github`.
It installs at its latest release, switched off: Settings > Plugins opens at it, beside what it may reach, and one press switches it on.

> Browse, in Settings > Plugins, and the plugins page on the website are being built.
> They will install from this list, on every build of Otium.

## What this repository is

- **The list.** `plugins/` holds one small file for each plugin in the store: which repository, which release, and the commit its tag names.
  Browse in the app, and the plugins page on the website, will show what is listed here and nothing else.
- **Pointers, not code.** A plugin's code stays in its author's repository, with its issues and its history.
  A release is pinned by its commit, and served from an archive built once with its sha256 in the index, so a tag moved later, or an account taken over, cannot change what users install.
- **Otium's own plugins** are listed like any other, each from its own repository: [GitHub](https://github.com/NoahTechInc/otium-github) and [Nord](https://github.com/NoahTechInc/otium-nord).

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
2. Run Check Plugin… on its folder in Otium: the checks here are the same.
3. Open a pull request here that adds `plugins/<id>.json` (see [`plugins/`](plugins/README.md)).
4. The checks run on that commit, and someone at Otium reads a plugin's first release before it is merged.
5. Once merged, the store offers it, from an archive built from that commit: everyone gets the same bytes.

An update merges on green checks alone, unless it asks for a new host or a new program, which is read again.
A plugin found harmful, or broken by a change to the API, is marked here, and Otium switches it off and says why.

## What is checked

| Check | What |
| --- | --- |
| Lint | the id, `plugin.json`, no file but Lua, JSON, Markdown and the images `plugin.json` names, a size limit for each |
| Load | the plugin loads in Otium's sandbox, within the load limit, with no error |
| Tests | the plugin's own tests, with the network and programs answered from recorded files |
| Benchmark | its load and each case of its tests on a vault of 10,000 notes: 1 ms and 100 ms. Over either is a warning for whoever reads the release, never a failure |

They are Otium's own code: an Otium release builds the program they run (`.github/checker.env` pins which), and Check Plugin… runs the same in the app.
The checks' page, with what the plugin asks for and its size, is in the run's summary.
A pull request's checks run this repository's scripts and pinned program as `main` has them, never the ones the pull request brings.

## What is served

`https://noahtechinc.github.io/otium-plugins/`, rebuilt when an entry is merged:

- **`index.json`**: every entry, with its archive's path, sha256 and size, and the plugin's `plugin.json` at that commit.
- **`archives/<id>-<version>.zip`**: the plugin as it is installed, without its tests and its images. Built once and kept, so a repository deleted later breaks no install.
- **`files/<id>/<version>/`**: its `plugin.json`, `README.md`, `icon.png` and images, for its page in the store.

## Licence

This list and Otium's own plugins are under the [Apache 2.0](LICENSE) licence.
Every other plugin keeps its own licence, in its own repository.
