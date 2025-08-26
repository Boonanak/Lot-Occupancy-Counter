# Lot-Occupancy-Counter

This repository is a implementation of a parking lot counter project in system verilog. The idea is that we are simulating a parking lot withg a single entry and exit gate. The parking lot is able to detect when cars move in and out of the lot via a pair of photosensors. When a car is obstructing the line of sight between the phototransmitters and the photorecievers, an ouput of one is indicated. By monitoring the events of these two sensors we are able to tell the behavior of the cars entering/exiting the lot. For example, the folling sequence indicates that a car enters the lot.

- Initially, both sensors are unblocked (i.e., the a and b signals are 00).
- Sensor a is blocked (i.e., the a and b signals are 10).
- Both sensors are blocked (i.e., the a and b signals are 11).
- Sensor a is unblocked (i.e., the a and b signals are 01).
- Both sensors become unblocked (i.e., the a and b signals are 00).

The reason that two sensors are utlized is to esnure that a car fully enters the lot, (or leaves), before taking it into account. For instance just a sequence of 00 and 10 alone does not count as entry, it has to go through the complete sequence to be counted.

