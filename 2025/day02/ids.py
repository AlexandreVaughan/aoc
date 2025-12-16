

def chunks(lst, n):
    """Yield successive n-sized chunks from lst."""
    for i in range(0, len(lst), n):
        yield lst[i:i + n]

def sum_invalid_ids(id_range_str):
    min_id, max_id = map(int, id_range_str.split("-"))
    return sum_invalid_id_range(min_id, max_id)


def sum_invalid_id_range(min_id, max_id):
    sum = 0
    for id_number in range(min_id, max_id + 1):
        if is_invalid_id(id_number):
            sum += id_number
    return sum

def is_invalid_id(id_number ):
    if  id_number == 0:
        return True
    number_seq = list(map(int, str(id_number)))
    len_seq = len(number_seq)
    semi_len = len_seq // 2

    for batch_size in range(1, semi_len + 1):
        previous_batch = []
        batch_found = True
        for batch in chunks(number_seq, batch_size):
            if previous_batch != [] and  batch != previous_batch:
                batch_found = False
                break
            previous_batch = batch
        if batch_found:
            return True
    return False


def process_input_file(file_path, operation):
    """
    Reads the inpput file entirely and creates an array by splitting the string using the comma separator

    :param file_path: Path to the file.
    :param operation: A function that takes a line as input and performs an operation.
    """
    try:
        with open(file_path, 'r') as file:
            content = file.read().strip()
            result = [x.strip() for x in content.split(',')]
            for id_range in result:
                operation(id_range)

            
    except FileNotFoundError:
        print(f"Error: File '{file_path}' not found.")
    except Exception as e:
        print(f"An error occurred: {e}")


def main():
    count_invalid = 0
    def operation(id_range):
        nonlocal count_invalid
        count_invalid += sum_invalid_ids(id_range)
    process_input_file("day02/input.txt", operation)
    print(f"Number of invalid IDs: {count_invalid}")

if __name__ == "__main__":
    main()
