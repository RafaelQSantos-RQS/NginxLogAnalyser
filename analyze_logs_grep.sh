#!/bin/bash

LOG_FILE="nginx-access.log"

echo "Top 5 IP addresses with the most requests:"
grep -oE '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+' "$LOG_FILE" | sort | uniq -c | sort -rn | head -5 | sed 's/^ *\([0-9]*\) \(.*\)/\2 - \1 requests/'

echo ""
echo "Top 5 most requested paths:"
grep -oE '"(GET|POST|PUT|DELETE|PATCH) [^ ]+' "$LOG_FILE" | sed 's/"[A-Z]* //' | sort | uniq -c | sort -rn | head -5 | sed 's/^ *\([0-9]*\) \(.*\)/\2 - \1 requests/'

echo ""
echo "Top 5 response status codes:"
grep -oE 'HTTP/1\.[01]" [0-9]+' "$LOG_FILE" | grep -oE '[0-9]+$' | sort | uniq -c | sort -rn | head -5 | sed 's/^ *\([0-9]*\) \(.*\)/\2 - \1 requests/'

echo ""
echo "Top 5 user agents:"
sed 's/.*" \(.*\)"$/\1/' "$LOG_FILE" | sed 's/^"//' | sort | uniq -c | sort -rn | head -5 | sed 's/^ *\([0-9]*\) \(.*\)/\2 - \1 requests/'
