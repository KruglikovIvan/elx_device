import 'dart:convert';

int stableIdFromString(String s) {
  const int p = 0x01000193; // FNV-1a 32
  int h = 0x811c9dc5;
  for (final b in utf8.encode(s)) {
    h ^= b;
    h = (h * p) & 0xffffffff;
  }
  return h & 0x7fffffff; // positive
}