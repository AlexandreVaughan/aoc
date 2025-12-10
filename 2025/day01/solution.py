
class Safe:
    def __init__(self):
        self.m_dial_position = 50
        self.m_null_dial_count = 0
        self.m_null_dial_hits = 0

    def turn_left(self, ticks):
        wasZero = (self.m_dial_position == 0)
        self.m_dial_position = self.m_dial_position - ticks
        while self.m_dial_position < 0:
            self.m_dial_position += 100
            self.m_null_dial_hits +=  0 if wasZero and self.m_dial_position != 0 else 1
        self._update_null_dial_count()

    def turn_right(self, ticks):
        self.m_dial_position = self.m_dial_position + ticks
        while self.m_dial_position > 99 :
            self.m_dial_position -= 100     
            self.m_null_dial_hits +=  1 if self.m_dial_position != 0 else 0
            
        self._update_null_dial_count()

    def _update_null_dial_count(self):
        if self.m_dial_position == 0:
            self.m_null_dial_count += 1
    
    def dial(self):
        return self.m_dial_position
    
    def execute(self, operation):
        direction = operation[0]
        ticks = int(operation[1:])
        if direction == 'L':
            self.turn_left(ticks)
        elif direction == 'R':
            self.turn_right(ticks)

    def null_dial_count(self):
        return self.m_null_dial_count
    
    def null_dial_hits(self):
        return self.m_null_dial_hits
    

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
    safe = Safe()
    process_file_line_by_line('day01/input.txt', safe.execute)
    print(f"Final dial position: {safe.dial()}")
    print(f"Number of times dial hit zero: {safe.null_dial_count()}")
    print(f"Number of times dial crossed zero: {safe.null_dial_hits()}")
    print(f"Total zero hits (count + crosses): {safe.null_dial_count() + safe.null_dial_hits()}")



if __name__ == "__main__":
    main()