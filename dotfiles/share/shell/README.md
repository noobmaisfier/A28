# Shell source

`kumi/` is cloned from <https://github.com/noobmaisfier/kumi> into
`~/.local/share/shell/kumi` and built by `build` into `~/.local/bin` as
`kumi` and `kumi-lockscreen`.

- `build` — compile the source and install the binaries.
- `update` — `build` plus build-stamp refresh, with the shell restarted
  too (`--no-restart` to skip).

`kumizo-kit` and the `kumizo` CLI are installed from crates.io, pinned to the
shell version. See the [kumi README](https://github.com/noobmaisfier/kumi) and
this repository README for the customization workflow.

License: MIT or Apache-2.0.
