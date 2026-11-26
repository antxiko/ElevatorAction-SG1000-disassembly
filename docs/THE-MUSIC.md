# The music

The sound chip is the SN76489 (port 0x7F): three tone channels and one noise channel. The engine (0x31B4) runs five 28-byte channels: the first three for music and two for effects, which mute the music channel they share while they play. The game asks for a sound by writing its order to 0xC2EF; the death tune (0x82) has priority and almost nothing cuts it. Notes come with duration, tempo, transpose, glide, volume and pitch envelopes, subroutines and repeats (orders 0xE0 to 0xEE).

The music is Taito's and no recordings are published. With the ROM at the root, `make musica` leaves the 28 pieces as MP3 in `docs/audio/` (`tools/musica.py`): it runs the ROM's engine frame by frame, records what it writes to the SN76489 and plays it on an emulated SN76489. The looping ones are cut after two passes, when the engine's whole state repeats.

| order | what it is | kind |
|---|---|---|
| 0x81 | the in-game tune | tune |
| 0x82 | the agent's death | tune |
| 0x83 | arriving on the roof (round 1) | tune |
| 0x84 | GAME OVER | tune |
| 0x85 | the time warning | tune |
| 0x86 | the door | effect |
| 0x87 | the agent's shot | effect |
| 0x88 | an enemy's shot (the same) | effect |
| 0x89 | the bullet hits a wall | effect |
| 0x8A | the impact (enemy hit, lamp) | effect |
| 0x8B | the jump | effect |
| 0x8C | the blow (kick, lamp on top) | effect |
| 0x8D | footsteps | effect |
| 0x8E | the agent falls down the shaft | tune |
| 0x8F | time up | tune |
| 0x90 | the lift | effect |
| 0x91 | the title | tune |
| 0x92 | stairs going up | effect |
| 0x93 | stairs going down | effect |
| 0x94 | the agent crushed | tune |
| 0x95 | an enemy crushed | effect |
| 0x96 | an enemy dies | effect |
| 0x97 | the lamp half way down | effect |
| 0x98 | the lamp hits the floor | effect |
| 0x99 | the document | effect |
| 0x9A | the bonus | effect |
| 0x9B | back to the doors | effect |
| 0x9C | arriving at the door | effect |
| 0x9D | the car | tune |
