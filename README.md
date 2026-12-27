# Symphonia 0.6.1 refuses a valid Matroska file whose chapter edition has no `EditionUID`

This repository supports a report to [pdeljanov/Symphonia](https://github.com/pdeljanov/Symphonia).

`fixtures/chapters-without-edition-uid.mkv` is a one-second invented Matroska file with one Opus track and one chapter whose `EditionEntry` carries no `EditionUID`.
`fixtures/chapters-with-edition-uid.mkv` is the control file with the element present.

```sh
cargo run --release --locked -- fixtures/chapters-without-edition-uid.mkv
ffprobe fixtures/chapters-without-edition-uid.mkv
```

Symphonia 0.6.1 prints `fixtures/chapters-without-edition-uid.mkv: DecodeError("mkv: missing edition uid")` and exits 1. `ffprobe` exits 0 and reads the file, as it does the control.

RFC 9559 omits schema attributes holding their default value ([section 5](https://www.rfc-editor.org/rfc/rfc9559.html#section-5)), and RFC 8794 gives an omitted `minOccurs` the value 0 ([section 11.1.6.4](https://www.rfc-editor.org/rfc/rfc8794.html#section-11.1.6.4)).
[RFC 9559 section 5.1.7.1.1](https://www.rfc-editor.org/rfc/rfc9559.html#section-5.1.7.1.1) gives `EditionUID` only `maxOccurs: 1`, so the element is optional and the file is valid.
The expected behaviour, asserted by the workflow, is that the file opens.

`fixtures/` is committed and `generate-fixtures.sh` makes the files from nothing with `ffmpeg`, `mkvmerge`, `python3` and `void-element.py`.

Versions: Symphonia 0.6.1 (crate checksum `d015c5c0558864665894b3f4cbd95e10abb01b9c868e751c72670f326a56360e`), Rust 1.85.0, `ffmpeg` and `ffprobe` 6.1.1-3ubuntu5, `mkvmerge` v82.0, Python 3.12.3.
[`reproduce.yml`](.github/workflows/reproduce.yml) runs the steps with Symphonia 0.6.1 and with `pdeljanov/Symphonia` main at commit `a0fded45fa47152393f544ce1a65fa56c9b3a46a`.

Prepared with the help of an AI.
