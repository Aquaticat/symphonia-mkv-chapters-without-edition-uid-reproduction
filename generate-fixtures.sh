#!/bin/sh
# Make every file under fixtures/ from nothing.
# Needs ffmpeg, mkvmerge and python3.
set -eu
cd "$(dirname "$0")"
work=$(mktemp --directory)
trap 'rm -rf "$work"' EXIT

printf '%s\n' \
  '<?xml version="1.0" encoding="UTF-8"?>' \
  '<Chapters>' \
  '  <EditionEntry>' \
  '    <EditionUID>42</EditionUID>' \
  '    <ChapterAtom>' \
  '      <ChapterUID>7</ChapterUID>' \
  '      <ChapterTimeStart>00:00:00.000000000</ChapterTimeStart>' \
  '      <ChapterDisplay>' \
  '        <ChapterString>Invented chapter</ChapterString>' \
  '        <ChapterLanguage>eng</ChapterLanguage>' \
  '      </ChapterDisplay>' \
  '    </ChapterAtom>' \
  '  </EditionEntry>' \
  '</Chapters>' \
  > "$work/chapters.xml"

ffmpeg -y -hide_banner -loglevel error \
  -f lavfi -i sine=frequency=440:sample_rate=48000:duration=1 \
  -ac 1 -c:a libopus -b:a 6k "$work/audio.mka"

mkvmerge --quiet --output "$work/chapters-with-edition-uid.mkv" \
  --chapters "$work/chapters.xml" "$work/audio.mka"

cp "$work/chapters-with-edition-uid.mkv" fixtures/chapters-with-edition-uid.mkv
python3 void-element.py "$work/chapters-with-edition-uid.mkv" \
  fixtures/chapters-without-edition-uid.mkv 45BC
