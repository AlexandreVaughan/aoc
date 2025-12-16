import day02.ids as ids
import pytest

def test_sum_invalid_id_none():
    inv_id_sum = ids.sum_invalid_id_range(1,2)
    assert inv_id_sum == 0

def test_count_invalid_id_two():
     inv_id_sum = ids.sum_invalid_id_range(11,22)
     assert inv_id_sum == 33

def test_count_invalid_id_some():
    inv_id_sum = ids.sum_invalid_id_range(95,115)
    assert inv_id_sum == 111+99
    inv_id_sum = ids.sum_invalid_id_range(998,1012)
    assert inv_id_sum == 1010+999
    inv_id_sum = ids.sum_invalid_id_range(1188511880,1188511890)
    assert inv_id_sum == 1188511885
    inv_id_sum = ids.sum_invalid_id_range(222220,222224)
    assert inv_id_sum == 222222

def test_is_invalid_id():
    assert ids.is_invalid_id(0)
    assert not ids.is_invalid_id(1)
    assert not ids.is_invalid_id(2)
    assert ids.is_invalid_id(11)
    assert ids.is_invalid_id(22)
    assert ids.is_invalid_id(99)
    assert ids.is_invalid_id(1010)
    assert ids.is_invalid_id(1188511885)
    assert ids.is_invalid_id(222222)
    assert not ids.is_invalid_id(1234)
    assert ids.is_invalid_id(446446)
    assert ids.is_invalid_id(38593859)

def test_is_invalid_id_part_2():
    assert ids.is_invalid_id(111)
    assert ids.is_invalid_id(999)
    assert ids.is_invalid_id(2121212121)
    assert not ids.is_invalid_id(100)
    assert not ids.is_invalid_id(110)


# def test_count_invalid_id_string():
#     inv_id_count = ids.sum_invalid_ids("11-22")
#     assert inv_id_count == 33
