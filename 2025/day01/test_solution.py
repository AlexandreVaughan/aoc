import solution
import pytest

@pytest.fixture
def safe():
    return solution.Safe()

def test_init_safe(safe):
    assert safe.dial() == 50

def test_turn_left_simple(safe):
    safe.turn_left(10)
    assert safe.dial() == 40

def test_turn_left_complex(safe):
    safe.turn_left(68)
    assert safe.dial() == 82

def test_turn_left_very_complex(safe):
    safe.turn_left(340)
    assert safe.dial() == 10


def test_turn_right_simple(safe):
    safe.turn_right(10)
    assert safe.dial() == 60

def test_turn_right_very_complex(safe):
    safe.turn_right(340)
    assert safe.dial() == 90


def test_turn_left_right_complex(safe):
    safe.turn_left(68)
    safe.turn_left(30)
    safe.turn_right(48)
    assert safe.dial() == 0

def test_execute_operation(safe):
    safe.execute("L68")
    safe.execute("L30")
    safe.execute("R48")
    assert safe.dial() == 0

def test_count_null_dials(safe):
    operations = [  "L68",
                    "L30",
                    "R48",
                    "L5",
                    "R60",
                    "L55",
                    "L1",
                    "L99",
                    "R14",
                    "L82"]
    for op in operations:
        safe.execute(op)
    assert safe.dial() == 32
    assert safe.null_dial_count() == 3

def test_count_null_dial_hits_operations(safe):
    operations = [  "L68",
                    "L30",
                    "R48",
                    "L5",
                    "R60",
                    "L55",
                    "L1",
                    "L99",
                    "R14",
                    "L82"]
    for op in operations:
        safe.execute(op)
    assert safe.dial() == 32
    assert safe.null_dial_hits()+safe.null_dial_count() == 6

def test_count_null_dial_hits(safe):
    safe.turn_left(68)
    assert safe.null_dial_hits() == 1
    safe = solution.Safe()
    safe.turn_left(340)
    assert safe.null_dial_hits() == 3
    safe = solution.Safe()
    safe.turn_right(60)
    assert safe.null_dial_hits() == 1
    safe = solution.Safe()
    safe.turn_right(1000)
    assert safe.null_dial_hits() == 10
    