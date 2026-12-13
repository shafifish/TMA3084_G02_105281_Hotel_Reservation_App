import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai/ai_service.dart';
import 'package:hotel_reservation_app/ai/fake_ai_service.dart';
import 'package:hotel_reservation_app/ai/with_backoff.dart';
import 'package:hotel_reservation_app/data/hotel.dart';
import 'package:hotel_reservation_app/data/hotel_repository.dart';

void main() {
  group('AiException', () {
    test('prints its own message',
        () => expect(AiException('Timed out.').toString(), 'Timed out.'));
    test('a rate limit carries the wait message', () {
      expect(RateLimitException().message, contains('Wait'));
    });
  });

  group('FakeAiService', () {
    test('records the prompt it was given', () async {
      final FakeAiService service = FakeAiService.answers('ok');
      await service.ask('how much is a double room');
      expect(service.lastPrompt, 'how much is a double room');
    });

    test('throws the failure it was built with', () {
      final FakeAiService service =
          FakeAiService.fails(AiException('Server error.'));
      expect(service.ask('x'), throwsA(isA<AiException>()));
    });
  });

  group('withBackoff', () {
    test('returns the value when the task succeeds first time', () async {
      final String value = await withBackoff<String>(() async => 'done');
      expect(value, 'done');
    });

    test('retries a rate limit then succeeds', () async {
      int calls = 0;
      final String value = await withBackoff<String>(
        () async {
          calls++;
          if (calls < 3) throw RateLimitException();
          return 'done';
        },
        first: const Duration(milliseconds: 1),
      );
      expect(value, 'done');
      expect(calls, 3);
    });

    test('gives up after the retry budget', () async {
      await expectLater(
        withBackoff<String>(
          () async => throw RateLimitException(),
          retries: 2,
          first: const Duration(milliseconds: 1),
        ),
        throwsA(isA<RateLimitException>()),
      );
    });
  });

  group('FakeHotelRepository', () {
    test('returns the hotels it was built with', () async {
      final FakeHotelRepository repo = FakeHotelRepository(seedHotels);
      expect((await repo.hotels()).length, 3);
    });

    test('keeps every reservation it is given', () async {
      final FakeHotelRepository repo = FakeHotelRepository(seedHotels);
      await repo.saveReservation(Reservation(
        id: 'r1',
        hotelId: 'h1',
        guestName: 'Shaf',
        phone: '0123456789',
        checkIn: DateTime(2026, 12, 20),
        guests: 2,
        roomType: 'Double Room',
      ));
      expect(repo.saved.single.guestName, 'Shaf');
    });
  });
}
