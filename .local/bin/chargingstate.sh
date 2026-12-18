#!/bin/sh

# Send a notification displaying that the battery is charging or discharging
# Pass 1 as an argument for charging, 0 for discharging
# Example usage: chargingnotify 1

# Check if argument is passed
[ $# != 1 ] && printf '0 or 1 must be passed as an argument.\nUsage: %s 0|1\n' "$0" && exit

export XAUTHORITY=/home/paul/.Xauthority
export DISPLAY=:0
export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/1000/bus"

BATTERY_CHARGING=$1

# Udev fires ACTION=="change" on every AC0 uevent (~every 2s while
# unplugged), not just when online actually flips. Only notify on a
# real charging<->discharging transition.
STATE_FILE=/home/paul/.cache/chargingstate.state
mkdir -p "$(dirname "$STATE_FILE")"
if [ -f "$STATE_FILE" ] && [ "$(cat "$STATE_FILE")" = "$BATTERY_CHARGING" ]; then
    exit 0
fi
printf '%s\n' "$BATTERY_CHARGING" > "$STATE_FILE"

BATTERY=$(upower -e | grep 'BAT')
BATTERY_LEVEL=$(upower -i $BATTERY | grep percentage | awk '{ print $2 }'| sed s/'%'/''/g)


# Send notifications
if [ "$BATTERY_CHARGING" -eq 1 ]; then
    notify-send -i charging "Battery is charging" "${BATTERY_LEVEL}% of battery charged." -u low -t 5000 -r 9991
elif [ "$BATTERY_CHARGING" -eq 0 ]; then
    notify-send -i discharging "Battery is discharging" "${BATTERY_LEVEL}% of battery remaining." -u low -t 5000 -r 9991
fi