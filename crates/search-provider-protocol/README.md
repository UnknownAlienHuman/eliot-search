# Local query wire

> Bounds on sources, objects, results, queries and time stated below describe current code. They are ceilings
> that [W3](../../docs/implementation/README.md#w3) removes; do not keep or extend them. The 8 MiB frame stays as the transport page size.

One parent-owned daemon child accepts one Query (request ID 1) and correlated Cancel frames over stdio.
A frame is a four-byte little-endian JSON body length followed by bounded Serde JSON. The shared 8 MiB
ceiling includes the prefix. Stdout contains one terminal; diagnostics use stderr.

See [FUNCTIONS.md](FUNCTIONS.md) for the actual DTOs, whole-item output bound and validation.
There is no authentication, pairing, grant, MAC, replay or endpoint protocol.
