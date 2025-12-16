
def calculate_joltage(batteries):
    """Calculate the total joltage of a list of batteries."""
    max_val_1 = 0; 
    current_joltage = 0;
    for i in range(len(batteries)):
        if batteries[i] <= max_val_1:
            continue
        max_val_1 = batteries[i]
        max_val_2 = 0;
        for j in range(i+1,len(batteries)):
            if batteries[j] <= max_val_2:
                continue
            max_val_2 = batteries[j]
            current_joltage = max(current_joltage,max_val_1 * 10 + max_val_2)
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