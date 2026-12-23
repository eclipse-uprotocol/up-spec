#
# Copyright (c) 2025 Contributors to the Eclipse Foundation
#
# See the NOTICE file(s) distributed with this work for additional
# information regarding copyright ownership.
#
# This program and the accompanying materials are made available under the
# terms of the Apache License Version 2.0 which is available at
# https://www.apache.org/licenses/LICENSE-2.0
#
# SPDX-FileType: SOURCE
# SPDX-License-Identifier: Apache-2.0
#
Feature: String representation of uProtocol UUIDs

  Scenario Outline:
    Developers using a uProtocol language library should be able to get the
    string representation of a UUID instance as specified by uProtocol's UUID
    specification.

    # [utest->req~uuid-hex-and-dash-write~1]
    # [utest->req~uuid-hex-and-dash-read~1]
    # [utest->dsn~uuid-hex-and-dash-write~1]
    # [utest->dsn~uuid-hex-and-dash-read~1]

    Given a UUID having MSB <uuid_msb> and LSB <uuid_lsb>
    When serializing the UUID to a hyphenated string
    Then the resulting hyphenated string is <hyphenated_string>
    And the original UUID can be recreated from the hyphenated string

    Examples:
      | uuid_msb           | uuid_lsb           | hyphenated_string                    |
      | 0x0000000000017000 | 0x8010101010101a1a | 00000000-0001-7000-8010-101010101a1a |

  Scenario Outline:
    Developers using a uProtocol language library should not be able to create a UUID from a
    hyphenated string that does not comply with uProtocol's UUID specification.

    In particular, it should not be possible to create UUIDs having the wrong version
    or variant identifier.

    # [utest->dsn~uuid-hex-and-dash-read-invalid~1]

    Given a UUID string representation <uuid_string>
    When deserializing the hyphenated string to a UUID
    Then the attempt fails

    Examples:
      | uuid_string                          | reason for failure     |
      | 00000000-0001-0000-8000-0000000000ab | wrong version (0b0000) |
      | 00000000-0001-1000-8000-0000000000ab | wrong version (0b0001) |
      | 00000000-0001-2000-8000-0000000000ab | wrong version (0b0010) |
      | 00000000-0001-3000-8000-0000000000ab | wrong version (0b0011) |
      | 00000000-0001-4000-8000-0000000000ab | wrong version (0b0100) |
      | 00000000-0001-5000-8000-0000000000ab | wrong version (0b0101) |
      | 00000000-0001-6000-8000-0000000000ab | wrong version (0b0110) |
      | 00000000-0001-8000-8000-0000000000ab | wrong version (0b1000) |
      | 00000000-0001-9000-8000-0000000000ab | wrong version (0b1001) |
      | 00000000-0001-a000-8000-0000000000ab | wrong version (0b1010) |
      | 00000000-0001-b000-8000-0000000000ab | wrong version (0b1011) |
      | 00000000-0001-c000-8000-0000000000ab | wrong version (0b1100) |
      | 00000000-0001-d000-8000-0000000000ab | wrong version (0b1101) |
      | 00000000-0001-e000-8000-0000000000ab | wrong version (0b1110) |
      | 00000000-0001-f000-8000-0000000000ab | wrong version (0b1111) |
      | 00000000-0001-7000-0000-0000000000ab | wrong variant (0b00)   |
      | 00000000-0001-7000-4000-0000000000ab | wrong variant (0b01)   |
      | 00000000-0001-7000-c000-0000000000ab | wrong variant (0b11)   |

  Scenario Outline:
    Developers using a uProtocol language library should not be able to create a UUID from
    malformed text that is not a valid RFC 9562 hex-and-dash string.

    In particular, inputs with misplaced, missing, or extra hyphens, non-hyphen separators,
    wrong lengths, non-hexadecimal characters, or surrounding decoration must be rejected.

    # [utest->dsn~uuid-hex-and-dash-read-malformed~1]
    # Empty strings and inputs with leading, trailing, or internal whitespace are also
    # malformed, but are omitted here because Gherkin trims table-cell edges and
    # single-token step matchers split on internal spaces.

    Given a UUID string representation <uuid_string>
    When deserializing the hyphenated string to a UUID
    Then the attempt fails

    Examples:
      | uuid_string                                   | reason for failure                                    |
      | 0000000-00001-7000-8000-0000000000ab          | hyphen at index 7 instead of 8 (7-5-4-4-12)           |
      | 00000000-00017-000-8000-0000000000ab          | hyphen at index 14 instead of 13 (8-5-3-4-12)         |
      | 00000000-0001-70008-000-0000000000ab          | hyphen at index 19 instead of 18 (8-4-5-3-12)         |
      | 00000000-0001-7000-80000-000000000ab          | hyphen at index 24 instead of 23 (8-4-4-5-11)         |
      | 00000000_0001_7000_8000_0000000000ab          | underscores instead of hyphens                        |
      | 00000000:0001:7000:8000:0000000000ab          | colons instead of hyphens                             |
      | 00000000-0001-7000-8000_0000000000ab          | underscore instead of hyphen at index 23              |
      | 00000000–0001-7000-8000-0000000000ab          | Unicode en dash (U+2013) instead of hyphen at index 8 |
      | 000000000001700080000000000000ab              | missing hyphens (32 hex digits)                       |
      | 00000000-0001-7000-80000000000000ab           | missing fourth hyphen (at index 23)                   |
      | 00000000-0001-7000-8000-000000-0000ab         | extra hyphen at index 30                              |
      | 00000000-0001-7000-8000-0000000000ab-         | trailing hyphen at index 36                           |
      | 00000000-0001-7000-8000-0000000000a           | too short (35 characters)                             |
      | 00000000-0001-7000-8000-0000000000abc         | too long (37 characters)                              |
      | 00000000-0001-7000-8000-0000000000ag          | non-hexadecimal character at index 35                 |
      | {00000000-0001-7000-8000-0000000000ab}        | surrounding braces                                    |
      | urn:uuid:00000000-0001-7000-8000-0000000000ab | URN prefix                                            |
