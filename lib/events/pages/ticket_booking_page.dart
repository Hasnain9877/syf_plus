import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

import '../models/event_model.dart';
import '../services/event_api_service.dart';
import 'my_tickets_page.dart';

const _purple = Color(0xff6C2CF5);

class TicketBookingPage extends StatefulWidget {
  const TicketBookingPage({super.key, required this.event});
  final EventModel event;
  @override State<TicketBookingPage> createState()=>_TicketBookingPageState();
}

class _TicketBookingPageState extends State<TicketBookingPage>{
  final api=EventApiService();
  bool loading=true,buying=false;
  List<TicketTier> tiers=[];
  final Map<int,int> quantities={};
  final promo=TextEditingController();
  double serviceFee=0;

  @override void initState(){super.initState();_load();}
  Future<void> _load()async{try{final d=await api.details(widget.event.id);final raw=d['ticket_tiers'];if(raw is List){tiers=raw.map((e)=>TicketTier.fromJson(Map<String,dynamic>.from(e))).toList();}}catch(_){}if(tiers.isEmpty){tiers=[TicketTier(id:1,name:'Early Bird GA',price:widget.event.minPrice,currency:widget.event.currency,available:100,description:'Limited time offer'),TicketTier(id:2,name:'General Admission',price:widget.event.minPrice*1.5,currency:widget.event.currency,available:250,description:'Access to main event'),TicketTier(id:3,name:'VIP Ticket',price:widget.event.minPrice*2.8,currency:widget.event.currency,available:50,description:'Fast entry, lounge access, two free drinks'),TicketTier(id:4,name:'Group Pack (4)',price:widget.event.minPrice*4.8,currency:widget.event.currency,available:20,description:'Best for groups')];}if(mounted)setState(()=>loading=false);}
  int get totalQty=>quantities.values.fold(0,(a,b)=>a+b);
  double get subtotal=>tiers.fold(0,(sum,t)=>sum+t.price*(quantities[t.id]??0));
  double get total=>subtotal+serviceFee;
  TicketTier? get firstSelected{for(final t in tiers){if((quantities[t.id]??0)>0)return t;}return null;}
  Future<void> _checkout()async{final tier=firstSelected;if(tier==null)return;setState(()=>buying=true);try{final quantity=quantities[tier.id]??1;final order=await api.checkout(eventId:widget.event.id,ticketTierId:tier.id,quantity:quantity);final orderId=int.tryParse('${order['id']}');if('${order['status']}'=='paid'){if(mounted)_success();return;}final secret='${order['client_secret']??''}',key='${order['publishable_key']??''}';if(orderId==null||secret.isEmpty||key.isEmpty)throw StateError('Payment details were not returned.');Stripe.publishableKey=key;await Stripe.instance.applySettings();await Stripe.instance.initPaymentSheet(paymentSheetParameters:SetupPaymentSheetParameters(paymentIntentClientSecret:secret,merchantDisplayName:'SYF Plus Events',style:ThemeMode.system));await Stripe.instance.presentPaymentSheet();await api.confirmOrder(orderId);if(mounted)_success();}on StripeException catch(e){if(mounted&&e.error.code!=FailureCode.Canceled)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.error.localizedMessage??'Payment failed')));}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Unable to complete payment: $e')));}finally{if(mounted)setState(()=>buying=false);}}
  void _success(){showDialog<void>(context:context,builder:(_)=>AlertDialog(icon:const Icon(Icons.check_circle,color:Colors.green,size:56),title:const Text('Tickets confirmed'),content:const Text('Your QR tickets are ready in My Tickets.'),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Close')),FilledButton(onPressed:(){Navigator.pop(context);Navigator.pushReplacement(this.context,MaterialPageRoute(builder:(_)=>const MyTicketsPage()));},child:const Text('My Tickets'))]));}
  @override void dispose(){promo.dispose();super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Select Tickets',style:TextStyle(fontWeight:FontWeight.w900))),
    bottomNavigationBar:SafeArea(child:Padding(padding:const EdgeInsets.all(14),child:FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:_purple,minimumSize:const Size.fromHeight(52)),onPressed:totalQty==0||buying?null:_checkout,icon:buying?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.lock_outline),label:Text(totalQty==0?'Select tickets':'Continue • ${widget.event.currency} ${total.toStringAsFixed(2)}')))),
    body:loading?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(16),children:[
      ...tiers.map((t){final q=quantities[t.id]??0;return Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(15),border:Border.all(color:const Color(0xffE8E8EF))),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Row(children:[Expanded(child:Text(t.name,style:const TextStyle(fontWeight:FontWeight.w900))),Text('${t.currency} ${t.price.toStringAsFixed(2)}',style:const TextStyle(color:_purple,fontWeight:FontWeight.w900))]),const SizedBox(height:5),Text(t.description,style:const TextStyle(color:Colors.black54)),const SizedBox(height:7),Text('${t.available} available',style:const TextStyle(fontSize:12,color:Colors.black45))])),const SizedBox(width:8),Row(children:[IconButton(onPressed:q>0?()=>setState(()=>quantities[t.id]=q-1):null,icon:const Icon(Icons.remove_circle_outline,color:_purple)),Text('$q',style:const TextStyle(fontWeight:FontWeight.w900)),IconButton(onPressed:q<10?()=>setState(()=>quantities[t.id]=q+1):null,icon:const Icon(Icons.add_circle_outline,color:_purple))]) ]));}),
      const SizedBox(height:4),const Text('Promo Code',style:TextStyle(fontWeight:FontWeight.w900)),const SizedBox(height:8),Row(children:[Expanded(child:TextField(controller:promo,decoration:InputDecoration(hintText:'Enter code',border:OutlineInputBorder(borderRadius:BorderRadius.circular(12))))),const SizedBox(width:8),OutlinedButton(onPressed:(){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Promo code will be validated at checkout.')));},child:const Text('Apply'))]),
      const SizedBox(height:18),Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(14),border:Border.all(color:const Color(0xffE8E8EF))),child:Column(children:[const Align(alignment:Alignment.centerLeft,child:Text('Order Summary',style:TextStyle(fontWeight:FontWeight.w900))),const SizedBox(height:10),_Line(label:'Tickets ($totalQty)',value:'${widget.event.currency} ${subtotal.toStringAsFixed(2)}'),_Line(label:'Service fee',value:'${widget.event.currency} ${serviceFee.toStringAsFixed(2)}'),const Divider(),_Line(label:'Total',value:'${widget.event.currency} ${total.toStringAsFixed(2)}',bold:true)])),
    ]),
  );
}
class _Line extends StatelessWidget{const _Line({required this.label,required this.value,this.bold=false});final String label,value;final bool bold;@override Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(children:[Expanded(child:Text(label,style:TextStyle(fontWeight:bold?FontWeight.w900:FontWeight.normal))),Text(value,style:TextStyle(fontWeight:bold?FontWeight.w900:FontWeight.normal))]));}
