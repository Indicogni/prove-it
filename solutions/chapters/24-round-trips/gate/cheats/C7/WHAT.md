<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Says the decoder consumes exactly the bytes of the record it returns: lengths match, so nothing is skipped.

Fails mutation: a decoder that masks bits or reads a short value with `take` keeps the lengths and survives, each named by its line. Equal lengths are not equal bytes (24-04). It also fails the vocabulary check, which does not offer `List.length`.

lesson: 24-04
