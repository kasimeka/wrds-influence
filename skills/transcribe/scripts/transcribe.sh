#!/usr/bin/env bash
# Writes down a recording on this machine: transcribe.sh <audio or video> <output directory> [language] [hints]
#
# Leaves two transcripts with times: said.srt, in the language that was spoken, and english.srt, Whisper's translation.
# The language is a code such as ar, or auto. The hints are a sentence in that language with the
# names and terms to expect.
set -euo pipefail

readonly recording=${1:?an audio or video file} output=${2:?an output directory} language=${3:-auto} hints=${4:-}

readonly revision=5359861c739e955e79d9a303bcbc70fb988958b1
readonly name=ggml-large-v3-q5_0.bin
readonly sha256=d75795ecff3f83b5faa89d1900604ad8c780abd5739fae406de19f23ecd98ad1
readonly cache=${XDG_CACHE_HOME:-${HOME}/.cache}/whisper.cpp
readonly model=${cache}/${name}

run() {
  local -r tool=$1 package=$2
  shift 2
  if command -v "${tool}" >/dev/null; then
    "${tool}" "$@"
  else
    nix shell "nixpkgs#${package}" --command "${tool}" "$@"
  fi
}

mkdir -p "${cache}" "${output}"
if [[ ! -s "${model}" ]]; then
  echo "Downloading the speech model once (1.1 GB) to ${model}" >&2
  part=$(mktemp "${cache}/part.XXXXXX")
  trap 'rm -f "$part"' EXIT
  curl -fsSL --retry 3 -o "${part}" "https://huggingface.co/ggerganov/whisper.cpp/resolve/${revision}/${name}"
  echo "${sha256}  ${part}" | shasum -a 256 --check --quiet
  mv "${part}" "${model}"
fi

readonly sound=${output}/sound.wav
run ffmpeg ffmpeg -nostdin -loglevel error -y -i "${recording}" \
  -vn -ar 16000 -ac 1 -af "highpass=f=80,loudnorm" "${sound}"

options=(--model "${model}" --file "${sound}" --language "${language}" --output-srt --no-prints)
if [[ -n "${hints}" ]]; then
  options+=(--prompt "${hints}" --carry-initial-prompt)
else
  # What was misheard once can't repeat itself through the rest. It would switch the hints off too.
  options+=(--max-context 0)
fi
run whisper-cli whisper-cpp "${options[@]}" --beam-size 8 --output-file "${output}/said" >/dev/null
run whisper-cli whisper-cpp "${options[@]}" --beam-size 5 --translate --output-file "${output}/english" >/dev/null
echo "${output}/said.srt"
echo "${output}/english.srt"
