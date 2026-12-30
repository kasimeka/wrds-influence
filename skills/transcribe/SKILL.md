---
name: transcribe
description:
  Write down a voice message, meeting or video on the user's own machine, then answer from what was said. Use when the
  user links or attaches a recording, or asks what is in one, in any language, dialects and mixed languages included.
license: CC-BY-4.0
---

# Transcribe

The recording stays on this machine: Whisper runs here, and only its model is downloaded, once.

1. **Get the file.** Save it from where it is, such as a Slack link through the Slack tools.
2. **Write hints:** one sentence in the spoken language with the people, screens and terms that can come up, foreign
   words in their own script. Take them from the project and from what is being worked on. They decide more than
   anything else whether names and foreign words come out right.
3. **Write it down.** `scripts/transcribe.sh <recording> <output directory> <language> "<hints>"` leaves `said.srt`, in
   the language spoken, and `english.srt`, Whisper's own translation. Speech that mixes languages gets the code of the
   one that carries the sentences: `ar` for Egyptian Arabic with English words in it. It needs `ffmpeg` and
   `whisper-cli`, and takes them from Nix when they are missing.
4. **Work out what was meant.** Read `said.srt`, and use `english.srt` only as a second opinion: it turns doubts into
   fluent sentences, and drops a "not". A word that makes no sense is often a name. Add what you recognise to the
   hints and run it again. A sentence that repeats over and over is Whisper lost in silence or crosstalk.
5. **Answer what the user asked**, with the time in the recording beside each point. Say who has to do it only when the
   speaker does. Quote what stayed unclear as it was heard, with your guess marked as one.

Done when: the whole recording is covered up to its last second, each point can be found at its time, and nothing
guessed reads as if it had been said.
