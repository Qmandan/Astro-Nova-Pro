import 'catalog.dart';
import 'catalog_engine.dart';
import 'star_events.dart';
import 'analysis.dart';

class HistoricalPosition {
 final DateTime utc; final CatalogReport report;
 HistoricalPosition(this.utc,this.report);
}
List<HistoricalPosition> historicalPositions(List<DateTime> dates,String path,List<CatalogEntry> entries)=>[for(final date in dates) HistoricalPosition(date,calculateCatalog(date,path,entries))];
double longitudeChange(double first,double last)=>norm(last-first+180)-180;
class TimedParan {
 final String first,second; final DateTime firstUtc,secondUtc;
 TimedParan(this.first,this.second,this.firstUtc,this.secondUtc);
 double get minutes=>firstUtc.difference(secondUtc).inMilliseconds.abs()/60000;
}
List<TimedParan> compareEvents(List<StarEvent> a,List<StarEvent> b,double tolerance){
 if(!tolerance.isFinite||tolerance<0)throw ArgumentError('Tolerans geçersiz');
 return [for(final x in a)for(final y in b)if(x.utc!=null&&y.utc!=null&&x.utc!.difference(y.utc!).inMilliseconds.abs()<=tolerance*60000)TimedParan(x.label,y.label,x.utc!,y.utc!)];
}
