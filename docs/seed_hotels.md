Add these three documents to the `hotels` collection by hand in the
Firebase console. Collection ID: hotels. Document IDs: h1, h2, h3.

h1
  name           Hotel Seri Pandan        (string)
  city           Kota Samarahan           (string)
  pricePerNight  180                      (number)
  latitude       1.46829                  (number)
  longitude      110.42905                (number)

h2
  name           Riverside Majestic       (string)
  city           Kuching                  (string)
  pricePerNight  260                      (number)
  latitude       1.55742                  (number)
  longitude      110.34390                (number)

h3
  name           Summer Lodge             (string)
  city           Kuching                  (string)
  pricePerNight  120                      (number)
  latitude       1.45502                  (number)
  longitude      110.45881                (number)

Then create an empty `reservations` collection. Firestore needs at least
one document, so add r0 with a single field placeholder = true, and delete
it after the app writes a real reservation.
