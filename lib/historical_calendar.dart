enum CivilCalendar { gregorian, julian }

/// Converts a civil calendar date to an equivalent proleptic Gregorian UTC
/// wall-clock value. Apply the historical timezone offset separately.
DateTime calendarWallTime(int year,int month,int day,{int hour=0,int minute=0,CivilCalendar calendar=CivilCalendar.gregorian}){
 if(year<1||year>9999||month<1||month>12||hour<0||hour>23||minute<0||minute>59)throw FormatException('Geçersiz tarih veya saat');
 final leap=year%4==0&&(calendar==CivilCalendar.julian||year%100!=0||year%400==0);
 final days=[31,leap?29:28,31,30,31,30,31,31,30,31,30,31];
 if(day<1||day>days[month-1])throw FormatException('Geçersiz takvim günü');
 final a=(14-month)~/12;
 final y=year+4800-a;
 final m=month+12*a-3;
 final base=day+(153*m+2)~/5+365*y+y~/4;
 final jdn=calendar==CivilCalendar.gregorian?base-y~/100+y~/400-32045:base-32083;
 return DateTime.utc(1970,1,1).add(Duration(days:jdn-2440588,hours:hour,minutes:minute));
}
