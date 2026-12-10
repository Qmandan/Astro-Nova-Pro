import 'dart:convert';
class HistoricalTime {
 final int start,end; final Map<String,dynamic> zones;
 HistoricalTime(String raw):this._(jsonDecode(raw) as Map<String,dynamic>);
 HistoricalTime._(Map<String,dynamic> d):start=d['start'] as int,end=d['end'] as int,zones=d['zones'] as Map<String,dynamic>;
 List<DateTime> candidates(DateTime wall,String zone){
  final rows=zones[zone] as List?; if(rows==null)throw FormatException('IANA saat dilimi bulunamadı: $zone');
  final w=wall.millisecondsSinceEpoch~/1000;
  if(w<start+86400||w>=end-86400)throw FormatException('Tarih desteklenen veri aralığı dışında. Manuel UTC farkı girin.');
  final result=<DateTime>[];
  for(var i=0;i<rows.length;i++){
   final row=rows[i] as List; final t=w-(row[1] as int); final next=i+1<rows.length?(rows[i+1] as List)[0] as int:end;
   if(t>=(row[0] as int)&&t<next)result.add(DateTime.fromMillisecondsSinceEpoch(t*1000,isUtc:true));
  }
  result.sort();return result;
 }
}
