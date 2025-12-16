
MAX_LEVEL = 12

def calculate_joltage(batteries):
    """Calculate the total joltage of a list of batteries."""
    max_vals= [0]*MAX_LEVEL
    current_joltage = 0;

    return _calculate_joltage(batteries, max_vals, current_joltage, - 1, 0)


def _calculate_joltage(batteries, max_vals, current_joltage, index_offset,level):
    for j in range(index_offset+1,len(batteries)):
        if batteries[j] <= max_vals[level]:
            continue
        max_vals[level] = batteries[j]
        for i in range(level+1,MAX_LEVEL):
            max_vals[i]=0
        if level + 1 < MAX_LEVEL:
            current_joltage = _calculate_joltage(batteries, max_vals, current_joltage, j, level + 1)
        else:
            current_joltage = _update_current_joltage(max_vals, current_joltage)
    return current_joltage

def _update_current_joltage(max_vals, current_joltage):
    sum_joltage = 0
    len_max_vals = len(max_vals)
    for i in range(len_max_vals):
        sum_joltage += max_vals[i]*(10**(len_max_vals - i - 1))
    current_joltage = max(current_joltage,sum_joltage)
    return current_joltage


    
    


def process_file_line_by_line(file_path, operation):
    """
    Reads a file line by line and applies the given operation to each line.

    :param file_path: Path to the file.
    :param operation: A function that takes a line as input and performs an operation.
    """
    try:
        with open(file_path, 'r') as file:
            for line in file:
                # Strip newline characters and apply the operation
                operation(line.strip())
    except FileNotFoundError:
        print(f"Error: File '{file_path}' not found.")
    except Exception as e:
        print(f"An error occurred: {e}")



    


def main():   
    total_joltage = 0

    def execute(line):
        nonlocal total_joltage
        battery = list(map(int, line))
        total_joltage += calculate_joltage(battery)

    process_file_line_by_line('day03/input.txt', execute)
    print(f"Calculated joltage: {total_joltage}")



if __name__ == "__main__":
    main()