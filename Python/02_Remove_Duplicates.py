# 02_Remove_Duplicates.py
# You are given a string, remove all the duplicates and print the unique string.
# Use loop in Python.

def remove_duplicates(s: str) -> str:
    seen = ""
    result = ""
    for ch in s:
        if ch not in seen:
            seen += ch
            result += ch
    return result


if __name__ == "__main__":
    test_strings = [
        "hello world",
        "aabbccdd",
        "PlatinumRx Assignment",
    ]
    for s in test_strings:
        print(f"Original: {s!r} -> Unique: {remove_duplicates(s)!r}")
