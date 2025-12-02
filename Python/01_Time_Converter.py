# 01_Time_Converter.py
# Given number of minutes, convert it into human readable form.
# Example: 130 -> "2 hrs 10 minutes"

def minutes_to_readable(total_minutes: int) -> str:
    if total_minutes < 0:
        raise ValueError("Minutes cannot be negative")

    hours = total_minutes // 60
    minutes = total_minutes % 60

    parts = []

    if hours > 0:
        if hours == 1:
            parts.append("1 hr")
        else:
            parts.append(f"{hours} hrs")

    if minutes > 0 or hours == 0:
        # If 0 minutes and 0 hours, show "0 minutes"
        if minutes == 1:
            parts.append("1 minute")
        else:
            parts.append(f"{minutes} minutes")

    return " ".join(parts)


if __name__ == "__main__":
    # Example usages
    examples = [130, 110, 0, 59, 60, 61]
    for m in examples:
        print(f"{m} -> {minutes_to_readable(m)}")
