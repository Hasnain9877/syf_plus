import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/event_model.dart';
import 'ticket_booking_page.dart';

const _purple=Color(0xff6C2CF5);

class EventDetailPage extends StatelessWidget{
  const EventDetailPage({super.key,required this.event}); final EventModel event;
  @override Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xffF7F7FA),
    bottomNavigationBar:SafeArea(child:Container(padding:const EdgeInsets.fromLTRB(16,10,16,14),color:Colors.white,child:Row(children:[Expanded(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('From',style:TextStyle(fontSize:12,color:Colors.black54)),Text('${event.currency} ${event.minPrice.toStringAsFixed(2)}',style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900))])),Expanded(child:FilledButton(style:FilledButton.styleFrom(backgroundColor:_purple,minimumSize:const Size.fromHeight(50)),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>TicketBookingPage(event:event))),child:const Text('Get Tickets')))]))),
    body:CustomScrollView(slivers:[
      SliverAppBar(expandedHeight:270,pinned:true,backgroundColor:Colors.white,actions:[IconButton.filledTonal(onPressed:(){},icon:const Icon(Icons.share_outlined)),IconButton.filledTonal(onPressed:(){},icon:const Icon(Icons.favorite_border)),const SizedBox(width:8)],flexibleSpace:FlexibleSpaceBar(background:Stack(fit:StackFit.expand,children:[event.coverUrl.isEmpty?Container(decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xff22054F),_purple])),child:const Icon(Icons.celebration,color:Colors.white,size:90)):Image.network(event.coverUrl,fit:BoxFit.cover),Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.transparent,Colors.black45])))]))),
      SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(event.title,style:const TextStyle(fontSize:27,fontWeight:FontWeight.w900,height:1.12)),const SizedBox(height:10),Text(DateFormat('EEEE, MMMM d • h:mm a').format(event.startsAt),style:const TextStyle(fontWeight:FontWeight.w800)),const SizedBox(height:12),
        _InfoTile(icon:Icons.location_on_outlined,title:event.venue,subtitle:event.city.isEmpty?'Location details from organizer':event.city,trailing:'View Map'),
        _InfoTile(icon:Icons.person_outline,title:'Hosted by ${event.organizerName}',subtitle:'Verified event organizer',trailing:'Follow'),
        const SizedBox(height:8),
        const Text('Attendees',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900)),const SizedBox(height:10),Row(children:[...List.generate(5,(i)=>Align(widthFactor:.78,child:CircleAvatar(radius:20,backgroundColor:Colors.primaries[i].shade100,child:Icon(Icons.person,color:Colors.primaries[i].shade700)))),const SizedBox(width:8),const CircleAvatar(radius:20,child:Text('+337',style:TextStyle(fontSize:11)))]),
        const SizedBox(height:22),const Text('About This Event',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900)),const SizedBox(height:8),Text(event.description.isEmpty?'Join us for an unforgettable event experience. Full details will be announced by the organizer.':event.description,style:const TextStyle(height:1.55,color:Colors.black87)),const SizedBox(height:8),Wrap(spacing:8,runSpacing:8,children:[Chip(label:Text(event.category)),const Chip(label:Text('18+ Event')),const Chip(label:Text('Dress to impress'))]),
        const SizedBox(height:22),const Text('Lineup',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900)),const SizedBox(height:10),Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14)),child:const ListTile(contentPadding:EdgeInsets.zero,leading:CircleAvatar(radius:26,child:Icon(Icons.music_note)),title:Text('Featured Artist / Speaker',style:TextStyle(fontWeight:FontWeight.w900)),subtitle:Text('Performance schedule available soon'),trailing:Text('8:00 PM'))),
        const SizedBox(height:22),const Text('What to know',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900)),const SizedBox(height:8),const _Policy(icon:Icons.verified_user_outlined,title:'Secure ticketing',body:'Your ticket includes a unique QR code for fast check-in.'),const _Policy(icon:Icons.accessible_forward,title:'Accessibility',body:'Contact the organizer for accessibility arrangements.'),const _Policy(icon:Icons.info_outline,title:'Refund policy',body:'Refund terms are provided by the event organizer.'),
        const SizedBox(height:28),
      ])))
    ]),
  );
}
class _InfoTile extends StatelessWidget{const _InfoTile({required this.icon,required this.title,required this.subtitle,required this.trailing});final IconData icon;final String title,subtitle,trailing;@override Widget build(BuildContext context)=>ListTile(contentPadding:EdgeInsets.zero,leading:CircleAvatar(backgroundColor:_purple.withOpacity(.1),child:Icon(icon,color:_purple)),title:Text(title,style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text(subtitle),trailing:Text(trailing,style:const TextStyle(color:_purple,fontSize:12,fontWeight:FontWeight.w800)));}
class _Policy extends StatelessWidget{const _Policy({required this.icon,required this.title,required this.body});final IconData icon;final String title,body;@override Widget build(BuildContext context)=>ListTile(contentPadding:EdgeInsets.zero,leading:Icon(icon,color:_purple),title:Text(title,style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text(body));}
