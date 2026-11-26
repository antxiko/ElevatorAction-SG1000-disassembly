# Elevator Action (SG-1000) - commented disassembly

*(También [en castellano](README.es.md).)*

The commented disassembly of **Elevator Action** for the SG-1000: Taito's 1983 game as reprogrammed by Sega in 1985, on a 32 KB cartridge that starts at 0x0000.

- **100%** of the binary explained: 17,431 bytes of code and 15,337 of named data, not one byte unassigned.
- **46.2%** of the listing commented, 952 routines and labels, none below 10% comments.
- The listing reassembles into the original ROM **byte for byte**.
- Measured against the MSX version: out of 8,174 sequences of six instructions, only one matches. It is a program written from scratch.
- Fifteen buildings with their red doors, painted from the ROM's data and graphics; enemies that think with lists of rules and press a virtual joypad; SK-1100 keyboard support; and two slips you can see in the code.

The website: <https://antxiko.github.io/ElevatorAction-SG1000-disassembly/>
(in Spanish: <https://antxiko.github.io/ElevatorAction-SG1000-disassembly/es/>).

## Reproducing it

The ROM image is not distributed. Put yours at the root as `elevator_sg.sg` (sha1 `f72b3e44...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to Taito and Sega, and to their rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
