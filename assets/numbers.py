import sys
import json

def process_numbers(numbers):
    count = len(numbers)
    total = sum(numbers)
    average = total / count if count else 0
    maximum = max(numbers) if numbers else None
    minimum = min(numbers) if numbers else None

    return {
        "count": count,
        "total": total,
        "average": average,
        "max": maximum,
        "min": minimum
    }

if __name__ == "__main__":
    # Accept numbers as command-line arguments
    try:
        numbers = list(map(float, sys.argv[1:]))
    except ValueError:
        print(json.dumps({"error": "Please provide valid numbers."}))
        sys.exit(1)

    result = process_numbers(numbers)
    print(json.dumps(result))  # Output JSON to stdout
