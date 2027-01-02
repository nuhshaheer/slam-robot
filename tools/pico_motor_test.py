"""Bench test: spin one DC motor with a Raspberry Pi Pico W and an L298N.

Runs on the Pico (MicroPython), not on the laptop. No encoder needed.
It turns the motor slowly forward, stops, turns it in reverse, and stops.
The whole test takes about 14 seconds, then the motor stays off.

Wiring (L298N channel A):
    Pico GP16 -> L298N ENA   (take the ENA jumper off first; use the signal
                              pin in line with IN1, NOT the 5 V pin behind it)
    Pico GP17 -> L298N IN1
    Pico GP18 -> L298N IN2
    Pico GND  -> L298N GND
    12 V +    -> L298N 12V
    12 V -    -> L298N GND   (same screw terminal as the Pico GND)
    Motor     -> L298N OUT1 and OUT2 (either way round)

Do NOT connect the L298N's 5V terminal to the Pico: the Pico gets its power
from USB. Plug in the 12 V supply last and unplug it first.
"""

import time

from machine import PWM, Pin

ENA_PIN = 16
IN1_PIN = 17
IN2_PIN = 18

PWM_HZ = 1000
MAX_PERCENT = 60  # never drive the motor harder than this in the bench test
STEP_PERCENT = 5
STEP_SECONDS = 0.15
HOLD_SECONDS = 2
PAUSE_SECONDS = 1

# Direction pins start low so the motor stays still while the rest is set up.
in1 = Pin(IN1_PIN, Pin.OUT, value=0)
in2 = Pin(IN2_PIN, Pin.OUT, value=0)
ena = PWM(Pin(ENA_PIN))
ena.freq(PWM_HZ)
ena.duty_u16(0)


def set_power(percent):
    percent = max(0, min(MAX_PERCENT, percent))
    ena.duty_u16(percent * 65535 // 100)


def motor_off():
    ena.duty_u16(0)
    in1.value(0)
    in2.value(0)


def run(name, in1_level, in2_level):
    """Ramp up, hold, ramp down. Direction only changes while power is 0."""
    motor_off()
    in1.value(in1_level)
    in2.value(in2_level)
    print(name, "- speeding up")
    for percent in range(0, MAX_PERCENT + 1, STEP_PERCENT):
        set_power(percent)
        time.sleep(STEP_SECONDS)
    print(name, "- holding at", MAX_PERCENT, "% power")
    time.sleep(HOLD_SECONDS)
    print(name, "- slowing down")
    for percent in range(MAX_PERCENT, -1, -STEP_PERCENT):
        set_power(percent)
        time.sleep(STEP_SECONDS)
    motor_off()


try:
    print("Motor test starting. Keep fingers and wires clear of the shaft.")
    time.sleep(PAUSE_SECONDS)
    run("FORWARD", 1, 0)
    time.sleep(PAUSE_SECONDS)
    run("REVERSE", 0, 1)
    print("RESULT: finished. The motor should have turned both ways.")
finally:
    # Runs even if the test is interrupted or crashes.
    motor_off()
    print("Motor off.")
