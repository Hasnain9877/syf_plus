import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/event_model.dart';
import '../services/event_api_service.dart';
import 'event_detail_page.dart';

class EventCalendarPage extends StatefulWidget {
  const EventCalendarPage({super.key});
  @override State<EventCalendarPage> createState() => _EventCalendarPageState();
}
class _EventCalendarPageState extends State<EventCalendarPage> {
  DateTime selected = DateTime.now();
  late Future<List<EventModel>> future;
  @override void initState(){super.initState();future=EventApiService().events();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Calendar / Upcoming',style:TextStyle(fontWeight:FontWeight.w900))),
    body:FutureBuilder<List<EventModel>>(future:future,builder:(_,s){
      final rows=s.data??const<EventModel>[];
      final month=DateTime(selected.year,selected.month,1); final days=DateUtils.getDaysInMonth(month.year,month.month); final offset=month.weekday%7;
      return ListView(padding:const EdgeInsets.all(16),children:[
        Row(children:[IconButton(onPressed:()=>setState(()=>selected=DateTime(selected.year,selected.month-1,1)),icon:const Icon(Icons.chevron_left)),Expanded(child:Text(DateFormat('MMMM yyyy').format(selected),textAlign:TextAlign.center,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900))),IconButton(onPressed:()=>setState(()=>selected=DateTime(selected.year,selected.month+1,1)),icon:const Icon(Icons.chevron_right))]),
        const Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[Text('S'),Text('M'),Text('T'),Text('W'),Text('T'),Text('F'),Text('S')]),
        const SizedBox(height:8),
        GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:7,mainAxisSpacing:5,crossAxisSpacing:5),itemCount:offset+days,itemBuilder:(_,i){if(i<offset)return const SizedBox();final day=i-offset+1;final has=rows.any((e)=>e.startsAt.year==selected.year&&e.startsAt.month==selected.month&&e.startsAt.day==day);final active=day==selected.day;return InkWell(onTap:()=>setState(()=>selected=DateTime(selected.year,selected.month,day)),child:Container(decoration:BoxDecoration(color:active?const Color(0xff6C2CF5):Colors.transparent,shape:BoxShape.circle),child:Stack(alignment:Alignment.center,children:[Text('$day',style:TextStyle(color:active?Colors.white:Colors.black,fontWeight:active?FontWeight.w900:FontWeight.normal)),if(has)Positioned(bottom:3,child:Container(width:4,height:4,decoration:BoxDecoration(color:active?Colors.white:const Color(0xff6C2CF5),shape:BoxShape.circle)))])));}),
        const SizedBox(height:22),
        const Text('Upcoming Events',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900)),const SizedBox(height:10),
        if(s.connectionState==ConnectionState.waiting)const Center(child:CircularProgressIndicator()) else ...rows.map((e)=>Card(child:ListTile(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>EventDetailPage(event:e))),leading:SizedBox(width:48,child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(DateFormat('MMM').format(e.startsAt).toUpperCase(),style:const TextStyle(fontSize:11,color:Color(0xff6C2CF5),fontWeight:FontWeight.w800)),Text('${e.startsAt.day}',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900))])),title:Text(e.title,style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text('${DateFormat('h:mm a').format(e.startsAt)} • ${e.venue}'),trailing:const Icon(Icons.chevron_right))))
      ]);
    }),
    floatingActionButton:FloatingActionButton(onPressed:(){},child:const Icon(Icons.add)),
  );
}
