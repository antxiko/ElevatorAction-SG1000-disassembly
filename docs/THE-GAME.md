# The game

A spy works his way down a thirty-storey building, from the roof to the car waiting in the basement. On the way he
has to go through every red door, where the documents are. Enemy agents come out of the other doors; they shoot,
jump, duck and use the lifts just like him.

## The controls

| control | what it does |
|---|---|
| left / right | walk |
| down | duck (on a floor or on top of a lift car) |
| up, in front of a red door | go in for the document |
| up / down, at the foot of a staircase | climb up or down |
| up / down, inside a lift car | drive the lift (only when it is stopped at a floor) |
| button 1 | shoot (three bullets at a time at most) |
| button 2 | jump; you can change sides in mid-air |
| the SG-1000's PAUSE button | pause (it comes in through the NMI, 0x0066) |

On the title screen, a button on joypad 1 starts a one-player game and one on joypad 2 a two-player game, taking
turns: whoever loses a life hands over to the other (`lee_mandos` folds both buttons of each joypad into one bit).
With the SK-1100 keyboard (or on an SC-3000) you can also play with keys: the game checks whether the keyboard's
8255 answers (`mira_teclado`, 0x1AC5) and if so reads a few key rows on top of the joypads (`lee_teclado`, 0x19BF).

## Rounds and buildings

There are fifteen buildings with the same plan and different red doors. Each round picks one at random within its
band (`ronda_nueva`, 0x008E): the first of the band comes up with probability 1/2 and the other two with 1/4 each.

| round | buildings |
|---|---|
| 1 | 0, 1 or 2 |
| 2 | 3, 4 or 5 |
| 3 | 6, 7 or 8 |
| 4 | 9, 10 or 11 |
| 5 onwards | 12, 13 or 14 |

In the first round the agent walks across the roof and goes down in the first lift (`entrada_azotea`, 0x41C5).

## The documents and the car

Going through a red door is worth **500 points** and the door stops being red. If the agent reaches the basement
with red doors left, he jumps out of the lift and the view climbs floor by floor up to the first missing one, where
he appears again (`vuelve_a_puertas`, 0x4581). With all of them done, he walks to the car, jumps in and the car
drives off: on the way it pays **1,000 points per round** (round 3 gives 3,000) and the next round begins.

## The points

| how | points | with the floor in the dark |
|---|---|---|
| an enemy shot | 100 | 150 |
| an enemy kicked (jumping) | 150 | 200 |
| the lamp falls on an enemy | 300 | |
| an enemy crushed by the lift the agent is riding | 300 | |
| a document | 500 | |
| the car, per round | 1,000 | |

There is **one extra life at 10,000 points**, just one per player. A game starts with three lives and the high
score at 10,000.

## The lamps

There are 36 lamps hanging from the ceiling. Shooting one makes it fall; when it hits the floor the screen goes
dark for about 256 frames (`apaga_luces` turns the colour of 38 tiles black). While it lasts, shots and kicks are
worth more. If the lamp lands on an enemy, it is 300.

## Ways to die

- An enemy bullet, standing or crouching; in the air, the bullet knocks him down.
- A lift car coming down on him, or being squeezed between the top of a car and the ceiling.
- Falling down a lift shaft.

Touching an enemy does no harm: the collision between them is only checked with the agent in the air, and then it
is a kick (`choques_agente`, 0x3F0E).

## The clock

From the start of a round, the game counts blocks of 256 frames (`reloj`, 0x02F5). At block 59 a warning plays
(sound 0x85) and at block 60 time is up: another tune plays (0x8F), enemies come out without waiting and they are the
ones in the last row of the table. 60 blocks are 15,360 game frames, a little over four minutes.

## The demo

If nothing is pressed, the title gives way to three demos in turn: round 3 in building 0, with the view starting
at three different heights and the agent driven by recorded inputs (`demos`, 0x59F5: pairs of input and frames).
