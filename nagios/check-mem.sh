
#!/bin/bash

TOTAL=$(free -m | awk '/Mem:/ {print $2}')
USED=$(free -m | awk '/Mem:/ {print $3}')

if [ "$TOTAL" -eq 0 ]; then
    echo "UNKNOWN - Unable to read memory"
    exit 3
fi

PERCENT=$((USED * 100 / TOTAL))

if [ "$PERCENT" -ge 90 ]; then
    echo "CRITICAL - Memory usage: ${PERCENT}%"
    exit 2
elif [ "$PERCENT" -ge 80 ]; then
    echo "WARNING - Memory usage: ${PERCENT}%"
    exit 1
else
    echo "OK - Memory usage: ${PERCENT}%"
    exit 0
fi
