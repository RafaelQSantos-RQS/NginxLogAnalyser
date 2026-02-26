#!/bin/bash

show_help() {
	echo "Usage: $(basename "$0") [OPTIONS]"
	echo ""
	echo "Analyze nginx access logs"
	echo ""
	echo "Options:"
	echo "  -d, --directory DIR    Directory containing the log file (default: current directory)"
	echo "  -f, --file FILE       Log file name (default: nginx-access.log)"
	echo "  -h, --help            Show this help message"
	echo ""
	echo "Examples:"
	echo "  $(basename "$0")"
	echo "  $(basename "$0") -d /var/log/nginx"
	echo "  $(basename "$0") -d /var/log -f access.log"
}

LOG_DIR="."
LOG_FILE="nginx-access.log"

while [[ $# -gt 0 ]]; do
	case $1 in
	-d | --directory)
		LOG_DIR="$2"
		shift 2
		;;
	-f | --file)
		LOG_FILE="$2"
		shift 2
		;;
	-h | --help)
		show_help
		exit 0
		;;
	*)
		echo "Unknown option: $1"
		show_help
		exit 1
		;;
	esac
done

LOG_PATH="$LOG_DIR/$LOG_FILE"

if [[ ! -f "$LOG_PATH" ]]; then
	echo "Error: Log file not found: $LOG_PATH"
	exit 1
fi

echo "Analyzing: $LOG_PATH"
echo ""

echo "Top 5 IP addresses with the most requests:"
awk '{print $1}' "$LOG_PATH" | sort | uniq -c | sort -rn | head -5 | awk '{print $2 " - " $1 " requests"}'

echo ""
echo "Top 5 most requested paths:"
awk '{print $7}' "$LOG_PATH" | sort | uniq -c | sort -rn | head -5 | awk '{print $2 " - " $1 " requests"}'

echo ""
echo "Top 5 response status codes:"
awk '{print $9}' "$LOG_PATH" | sort | uniq -c | sort -rn | head -5 | awk '{if($2 ~ /^[0-9]+$/) print $2 " - " $1 " requests"}'

echo ""
echo "Top 5 user agents:"
sed 's/.*" \(.*\)"$/\1/' "$LOG_PATH" | sed 's/^"//' | sort | uniq -c | sort -rn | head -5 | while read count ua; do
	echo "$ua - $count requests"
done
