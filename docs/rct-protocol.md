# RCT-Protokoll

RCT Power Storage DC/AC und Power Inverter sprechen das RCT-Protokoll per TCP, üblicherweise auf Port 8899. Ein Standardframe enthält Startbyte, Kommando, Länge, 32-Bit-Objektkennung, Nutzdaten und CRC. Mehrbytewerte werden Big Endian übertragen. Reservierte Bytes werden escaped. Die Prüfsumme nutzt CCITT mit Startwert 0xFFFF und Auffüllen ungerader Eingabelängen. TCP-Segmente können mitten in einem Frame enden. [Protokollreferenz](https://github.com/svalouch/python-rctclient/blob/636aabf077998f2e79f120acba3fcca160ff2026/docs/protocol_overview.rst)

| Objekt | Typ | Bedeutung |
|---|---|---|
| `0x7924ABD9` | String | Seriennummer |
| `0x4E49AEC5` | Float32 | AC-Wirkleistung des Wechselrichters in W |
| `0x400F015B` | Float32 | Batterieleistung in W, positiv für Entladung laut OpenAmpere und evcc |
| `0x959930BF` | Float32 | SoC, laut OpenAmpere und evcc als Faktor von 0 bis 1 |
| `0x91617C58` | Float32 | Netzleistung in W, Vorzeichen am Zielgerät prüfen |

Die ersten beiden Objekte sind Bestandteil des Probe. Die AC-Leistung ist als Wechselrichterwert zu beschriften. PV-Erzeugung, Hausverbrauch und Netzleistung benötigen jeweils ihre eigene fachliche Zuordnung. Stationskennung und Live-Daten werden für das eigene explizit gewählte Gerät abgefragt. Für Discovery zuerst Herstellermechanismen und Berechtigungen prüfen und manuelle Adresse als Fallback behalten. [OpenAmpere-Gerätedoku](https://github.com/Gr33ndev/OpenAmpere/blob/5f1f8a15387057e4597f42a4da4ea3d4eec5a01c/docs/devices/rct/power-storage.md)
