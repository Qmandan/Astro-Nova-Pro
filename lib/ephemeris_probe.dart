import 'ephemeris.dart';

/// Checks actual native calculation at the requested epoch, not entire file coverage.
/// Never silently substitutes a different engine.
ChartData probeEphemeris(Ephemeris engine, EngineSettings settings, DateTime epoch) {
 engine.checkSymbols();
 return settings.calculate(engine,epoch.toUtc(),0,0,'W');
}
