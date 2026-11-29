# Smoker Pipe Caps

Parametrische OpenSCAD-Modelle für 3D-druckbare Deckel eines dünnwandigen
Edelstahlrohrs, das an einem Räucherofen montiert wird.

## Projektumfang

Für dieses Projekt entstehen drei eigenständige OpenSCAD-Dateien. Jede Datei
beschreibt einen separaten Deckel und wird in einem eigenen Chat konstruiert,
parametrisiert und geprüft.

Die konkreten Dateinamen, Abmessungen und Varianten werden ergänzt, sobald die
jeweiligen Konstruktionen festgelegt sind.

## Konstruktionsziele

- passgenaue Aufnahme für das dünnwandige Edelstahlrohr
- parametrische Maße, damit Rohr- und Drucktoleranzen einfach angepasst werden können
- für den FDM-3D-Druck geeignete Geometrie
- klare Trennung der drei Deckelvarianten in eigene `.scad`-Dateien

## Verwendung

1. Die gewünschte `.scad`-Datei in [OpenSCAD](https://openscad.org/) öffnen.
2. Maße und Drucktoleranzen im Parameterbereich prüfen bzw. anpassen.
3. Mit **F6** rendern und das Modell auf Passung und Druckbarkeit prüfen.
4. Das Modell als STL exportieren und im Slicer für den 3D-Druck vorbereiten.

## Hinweise zum 3D-Druck

Die endgültige Ausrichtung, Schichthöhe, Wandstärke und das Material hängen von
der jeweiligen Deckelvariante und dem verwendeten Drucker ab. Vor dem Druck
des vollständigen Bauteils sollte die Passung mit einem kleinen Teststück
überprüft werden.

## Status

Das Projekt befindet sich im Aufbau. Die drei Deckel werden schrittweise in
separaten Konstruktions-Chats ergänzt.
