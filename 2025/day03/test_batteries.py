import batteries
import pytest

def test_battery_joltage():
    assert batteries.calculate_joltage([9,8,7,6,5,4,3,2,1,1,1,1,1,1,1]) == 987654321111
    assert batteries.calculate_joltage([8,1,1,1,1,1,1,1,1,1,1,1,1,1,9]) == 811111111119
    assert batteries.calculate_joltage([2,3,4,2,3,4,2,3,4,2,3,4,2,7,8]) == 434234234278
    assert batteries.calculate_joltage([8,1,8,1,8,1,9,1,1,1,1,2,1,1,1]) == 888911112111


