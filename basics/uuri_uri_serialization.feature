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
Feature: String representation of endpoint identfiers (UUri)

  Scenario Outline:
    Developers using a uProtocol language library should be able to get the URI
    string representation of a UUri instance as specified by the UUri specification.

    # [utest->req~uri-serialization~1]
    # [utest->dsn~uri-scheme~1]
    # [utest->dsn~uri-host-only~2]
    # [utest->dsn~uri-authority-mapping~1]
    # [utest->dsn~uri-path-mapping~3]

    Given a UUri having authority <authority_name>
    And having entity type <type_id>
    And having entity instance <instance_id>
    And having major version <version>
    And having resource identifier <resource_id>
    When serializing the UUri to a URI
    Then the resulting URI string is <uri_string>
    And the original UUri can be recreated from the URI string

    Examples:
      | authority_name | type_id | instance_id | version | resource_id | uri_string                       |
      | ""             |  0x0001 |      0x0001 |    0x01 |      0xa1fb | up:/1/1/1/A1FB                   |
      | "192.168.5.10" |  0x0001 |      0x0001 |    0x01 |      0xa1fb | up://192.168.5.10/1/1/1/A1FB     |
      | "[2001::7]"    |  0x0001 |      0x0001 |    0x01 |      0xa1fb | up://[2001::7]/1/1/1/A1FB        |
      | "my_vin"       |  0x0001 |      0x1000 |    0x02 |      0x001a | up://my_vin/1/1000/2/1A          |
      | "*"            |  0x0101 |      0x0001 |    0xa0 |      0xa1fb | up://*/101/1/A0/A1FB             |
      | "mcu1"         |  0xFFFF |      0x0001 |    0x01 |      0xa1fb | up://mcu1/FFFF/1/1/A1FB          |
      | "vcu.my_vin"   |  0x0101 |      0x01a4 |    0x01 |      0x8000 | up://vcu.my_vin/101/1A4/1/8000   |
      | "vcu.my_vin"   |  0x0101 |      0xFFFF |    0x01 |      0xa1fb | up://vcu.my_vin/101/FFFF/1/A1FB  |
      | "vcu.my_vin"   |  0xFFFF |      0xFFFF |    0x01 |      0xa1fb | up://vcu.my_vin/FFFF/FFFF/1/A1FB |
      | "vcu.my_vin"   |  0x0101 |      0x0001 |    0x00 |      0xa1fb | up://vcu.my_vin/101/1/0/A1FB     |
      | "vcu.my_vin"   |  0x0101 |      0x0001 |    0xFF |      0xa1fb | up://vcu.my_vin/101/1/FF/A1FB    |
      | "vcu.my_vin"   |  0x0101 |      0x0001 |    0x01 |      0x0000 | up://vcu.my_vin/101/1/1/0        |
      | "vcu.my_vin"   |  0x0101 |      0x0001 |    0x01 |      0xFFFF | up://vcu.my_vin/101/1/1/FFFF     |

  Scenario Outline:
    Developers using a uProtocol language library should not be able to create a UUri from a
    URI string that does not comply with the UUri specification.

    # [utest->req~uri-serialization~1]
    # [utest->dsn~uri-scheme~1]
    # [utest->dsn~uri-host-only~2]
    # [utest->dsn~uri-entity-instance-id~1]
    # [utest->dsn~uri-authority-mapping~1]
    # [utest->dsn~uri-path-mapping~3]

    Given a URI string <uri_string>
    When deserializing the URI to a UUri
    Then the attempt fails

    Examples:
      | uri_string                            | reason for failure                                    |
      | ""                                    | not a URI                                             |
      | "  "                                  | not a URI                                             |
      | "$$"                                  | not a URI                                             |
      | "up:"                                 | not a URI                                             |
      | "up:/"                                | not a URI                                             |
      | "/"                                   | not a URI                                             |
      | "//"                                  | not a URI                                             |
      | "//vcu.my_vin"                        | just an authority                                     |
      | "//vcu.my_vin//2A/1/A1FB"             | missing entity ID                                     |
      | "//vcu.my-vin/ABCD//1/A1FB"           | missing entity instance ID                            |
      | "//vcu.my_vin/101/2A//A1FB"           | missing version                                       |
      | "up://vcu.my_vin/101/2A/1/"           | missing resource ID                                   |
      | "//vcu.my-vin/10ABCD/1/A1FB"          | legacy three-segment format with packed instance ID   |
      | "//vcu.my_vin/101/1/1/A/unexpected"   | too many path segments                                |
      | "xy://vcu.my_vin/101/1/1/A"           | unsupported schema                                    |
      | "//vcu.my_vin/101/1/1/A?foo=bar"      | URI with query                                        |
      | "//vcu.my_vin/101/1/1/A#foo"          | URI with fragment                                     |
      | "//VCU.my-vin/101/1/1/A"              | server-based authority with upper-case letters        |
      | "//vcu.my-vin:1516/101/1/1/A"         | server-based authority with port                      |
      | "//user:pwd@vcu.my-vin/101/1/1/A"     | server-based authority with user info                 |
      | "//[2001:db87aa::8]/101/1/1/A"        | invalid IP literal authority                          |
      | "//MY_VIN/101/1/1/A"                  | registry-based authority with uppercase characters    |
      | "//reg_based:1516/101/1/1/A"          | registry-based authority name with invalid characters |
      | "up://vcu.my-vin/1G1/1/1/A1FB"        | non-hex entity type ID                                |
      | "/12345/2A/1/A1FB"                    | entity type ID exceeds max length                     |
      | "up://vcu.my-vin/101/G/1/A1FB"        | non-hex entity instance ID                            |
      | "/101/0/1/A1FB"                       | entity instance ID has zero value                     |
      | "/101/12345/1/A1FB"                   | entity instance ID exceeds max length                 |
      | "up:/101/1/G/A1FB"                    | non-hex version                                       |
      | "//vcu.my-vin/101/1/123/A1FB"         | version exceeds max length                            |
      | "/101/1/1/G1FB"                       | non-hex resource ID                                   |
      | "up://vcu.my-vin/101/1/1/12345"       | resource ID exceeds max length                        |
