# Voting Machine in Verilog

A 4-candidate electronic voting machine, designed in Verilog and tested in simulation.
An officer unlocks the machine for each voter, and each unlock allows exactly one vote.

## Features

- **Long-press voting:** a button must be held for about 10 clock cycles, so accidental taps are ignored
- **One vote per press:** holding a button for longer does not add more votes
- **Next voter lock:** the machine locks after each vote until the officer presses `next_voter`
- **Vote confirmation:** all 8 LEDs light up briefly when a vote is counted
- **Results mode:** hold a candidate's button to see their total in binary on the LEDs

## How it works

```
4 candidate buttons --> buttonControl (x4) --> lock (ready) --> voteLogger --> modeControl --> 8 LEDs
officer's button -----> buttonControl -------------^
```

| Module | Job |
|---|---|
| `buttonControl` | Gives one pulse after a button has been held long enough |
| `voteLogger` | Stores an 8-bit vote total for each candidate |
| `modeControl` | Drives the LEDs in voting mode and results mode |
| `votingMachine` | Top module: connects everything and contains the next voter lock |

## Inputs and outputs

| Signal | Direction | Description |
|---|---|---|
| `clock` | Input | System clock |
| `reset` | Input | Active high. Clears all votes and locks the machine |
| `mode` | Input | 0 = voting, 1 = results |
| `button1` to `button4` | Input | One button per candidate |
| `next_voter` | Input | Officer's button: allows one vote |
| `ready` | Output | 1 = unlocked, a vote will be accepted |
| `led[7:0]` | Output | Vote confirmation or vote total |

## Run the simulation

With [Icarus Verilog](https://bleyer.org/icarus/) and GTKWave installed:

```
iverilog -g2012 -o voting_sim design.sv testbench.sv
vvp voting_sim
gtkwave dump.vcd
```

It also runs on [EDA Playground](https://www.edaplayground.com) using Icarus Verilog.

## Test results

The testbench checks its own results. It tries to vote without permission, vote twice,
and press two buttons one clock cycle apart.

```
ok    ready before officer = 0
ok    ready after officer = 1
ok    ready after voting = 0
ok    candidate 1 votes = 1
ok    candidate 2 votes = 1
ok    candidate 3 votes = 1
ok    candidate 4 votes = 0
PASS
```

![Simulation waveform](waveform.png)



## Limitations

- Tested in simulation only, not on an FPGA board
- The hold and flash times are short (about 10 clock cycles) to keep the simulation fast. Real hardware needs much larger values
- Button inputs have no synchronizers, which real hardware would need
- Each total is 8 bits, so it returns to 0 after 255 votes
- The machine cannot identify voters. It relies on the officer to allow each person once

## Future work

- Add input synchronizers and run the design on an FPGA board
- Make the hold and flash times parameters
- Prevent the vote totals from overflowing


