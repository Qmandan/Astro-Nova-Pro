import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

String atlasFold(String s) => s.toLowerCase().replaceAll('ı','i').replaceAll('\u0307','').replaceAll('ç','c').replaceAll('ğ','g').replaceAll('ö','o').replaceAll('ş','s').replaceAll('ü','u');
class AtlasCity {
 final int id; final String name,country,zone,admin,search; final double lat,lon; final int population;
 AtlasCity(List<dynamic> r):id=r[0] as int,name=r[1] as String,country=r[6] as String,zone=r[9] as String,admin=r[7] as String,lat=(r[4] as num).toDouble(),lon=(r[5] as num).toDouble(),population=r[8] as int,search=atlasFold('${r[1]} ${r[2]} ${r[3]} ${r[6]}');
}
List<AtlasCity> parseAtlas(String raw)=>(jsonDecode(raw) as List).map((r)=>AtlasCity(r as List)).toList();
List<AtlasCity> searchAtlas(List<AtlasCity> cities,String query,String country){final terms=atlasFold(query.trim()).split(RegExp(r'\s+')).where((t)=>t.isNotEmpty).toList();return cities.where((c)=>(country.isEmpty||c.country==country)&&terms.every((t)=>c.search.contains(t))).take(100).toList();}
Future<List<AtlasCity>>? _cache;
Future<List<AtlasCity>> loadAtlas()=>_cache??=rootBundle.loadString('assets/atlas/cities.json').then((s)=>compute(parseAtlas,s)).catchError((Object e){_cache=null;throw e;});
Future<AtlasCity?> showCityAtlas(BuildContext context)=>Navigator.of(context).push<AtlasCity>(MaterialPageRoute(builder:(_)=>const CityAtlasPage()));
class CityAtlasPage extends StatefulWidget{const CityAtlasPage({super.key});@override State<CityAtlasPage> createState()=>_CityAtlasState();}
class _CityAtlasState extends State<CityAtlasPage>{
 late final Future<List<AtlasCity>> future=loadAtlas();String query='',country='';
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Dünya şehirleri atlası')),body:FutureBuilder<List<AtlasCity>>(future:future,builder:(context,s){if(s.hasError)return Center(child:Text('Atlas okunamadı: ${s.error}'));if(!s.hasData)return const Center(child:CircularProgressIndicator());final cities=s.data!;final results=searchAtlas(cities,query,country);return Column(children:[Padding(padding:const EdgeInsets.all(12),child:TextField(decoration:const InputDecoration(labelText:'Şehir veya alternatif adı',prefixIcon:Icon(Icons.search)),onChanged:(v)=>setState(()=>query=v))),Padding(padding:const EdgeInsets.symmetric(horizontal:12),child:TextField(decoration:const InputDecoration(labelText:'Ülke kodu (TR, DE, US…)'),onChanged:(v)=>setState(()=>country=v.trim().toUpperCase()))),Text('${cities.length} kayıt • İlk ${results.length} sonuç'),Expanded(child:ListView.builder(itemCount:results.length,itemBuilder:(context,i){final c=results[i];return ListTile(title:Text('${c.name} (${c.country})'),subtitle:Text('${c.admin} • ${c.zone}\n${c.lat}, ${c.lon}'),onTap:()=>Navigator.pop(context,c));})),const Text('GeoNames • CC BY 4.0')]);}));
}
