REQ-12  Reserve a room
The system shall accept a reservation only once the guest has supplied a
valid name, a valid phone number, a check-in date, and acceptance of the
hotel policy.

AC1  Given the booking form is open with nothing filled in
     When the guest taps Reserve
     Then an error appears under the name, the phone number, the check-in
     date and the hotel policy

AC2  Given the guest name is shorter than 3 characters
     When the guest taps Reserve
     Then "Name must have at least 3 characters" appears

AC3  Given the phone number has fewer than 10 digits
     When the guest taps Reserve
     Then "Use 10 or 11 digits, numbers only" appears

AC4  Given a valid name, a valid phone number, a chosen check-in date and an
     accepted policy
     When the guest taps Reserve
     Then the Choose Your Room screen opens

AC5  Given an error is showing under the name field
     When the guest types a valid name
     Then that error disappears
