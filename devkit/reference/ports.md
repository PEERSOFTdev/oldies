# I/O ports

Source: manual ch. 1 and 4, its port definition files, and the emulator's
`hardware-map.md`. Checked only where said.

**Any access to ports B8h to BFh, even a read, switches the machine off.**
Never scan through ports in a loop.

Where a BIOS [device call](bios-devices.md) does the job, use it: the system
assumes that it alone drives the hardware.

## How ports are addressed

The processor puts 16 address bits on the bus.

- **Internal registers**, 00h to 3Fh, answer only if the upper byte is 0. In
  assembly use `IN0` and `OUT0`. Turbo Pascal's `port[]` reaches them
  (checked by reading 38h to 3Ah).
- **External devices**, 80h and up, ignore the upper byte, except the clock.
- The clock needs the whole address in BC: `IN A,(C)` and `OUT (C),A`.

## Internal registers of the processor

The processor is an HD64180; its data book describes the bits.

- 00h to 09h: two serial channels. Channel 0 serves the modem, channel 1 the
  RS-232 socket.
- 0Ah, 0Bh: clocked serial port.
- 0Ch to 0Fh: timer 0, used by speech.
- 10h: control register of both timers.
- 14h to 17h: timer 1, the 75 Hz heartbeat, which also scans the keyboard.
  16h and 17h hold its reload value, 4096 by default. `SetSpeed` in A4LIB
  changes it to set the speed of the braille keyboard, felt for example when
  moving with the cursor keys; `GetSpeed` reads it. A smaller value is
  faster. The manual says never to reprogram this timer: everything else the
  heartbeat counts, such as delays and switching off when unused, changes
  with it (not checked). Put the old value back before your program ends.
- 18h: free running counter.
- 20h to 32h: two DMA channels and wait states.
- 33h, 34h: interrupt vector and control.
- 36h: memory refresh.
- 38h, 39h, 3Ah: CBR, BBR, CBAR, see [memory](memory.md).
- 3Eh, 3Fh: operating mode and I/O placement. Leave 3Fh alone.

## External ports

Each device answers in a block of eight addresses.

- **80h, write: modem control.** Bit 0 data terminal ready, bits 1 to 5 the
  modem's mode, bit 6 manual transmit, bit 7 loop the line.
- **88h, write: the sound converter** (8 bits), used for speech, tones,
  dialling and as the reference of the voltmeter.
- **89h, 8Ah, 8Ch, read: the braille keyboard**, three groups of keys.
- **90h to 97h: clock.** Hundredths, hour, minute, second, month, day, year,
  weekday, in that order from 90h.
- **190h to 197h: alarm time**, same order. **290h**: interrupt status (read)
  and mask (write). **291h**: clock command.
- **98h to 9Bh: disk controller:** status and command, track, sector, data.
- **A0h, write: power.** Bit 0 disk drive, bit 1 modem, bit 2 phone relay,
  bit 3 sound output.
- **A8h, read: inputs.** Bits 0 and 1 the two comparators of the voltmeter,
  bit 2 RS-232 CTS, bit 3 ringing, bit 5 modem carrier. Bits 2, 3 and 5 are 0
  when active.
- **B0h, write: outputs.** Bit 0 disk side, bit 1 drive select, bits 2 and 3
  reset and prepare the PC keyboard, bit 4 speech filter, bit 5 what feeds the
  phone line (converter or modem), bit 6 which pair of voltmeter inputs, bit 7
  RS-232 RTS. Bits 1, 2, 3 and 7 act when 0.
- **B8h: power off.** See the warning above.
- C0h to FFh: unused.

## Write-only latches

80h, A0h and B0h cannot be read, so the system keeps a copy of what it wrote.
On a Standard model:

- B0h: copy at C438h
- 80h: copy at C439h
- A0h: copy at C43Ah
- 88h: copy at C43Bh

To change one bit, take the copy, change the bit, store it back and write the
port, with interrupts off for those few instructions, because the heartbeat
changes these too. Turn interrupts on again straight away.
