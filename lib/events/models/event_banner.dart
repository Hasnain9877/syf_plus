class EventBanner {
  const EventBanner({required this.id, required this.imageUrl, this.title='', this.subtitle='', this.buttonText='', this.actionType='none', this.actionValue=''});
  final int id; final String imageUrl,title,subtitle,buttonText,actionType,actionValue;
  factory EventBanner.fromJson(Map<String,dynamic> j)=>EventBanner(id:int.tryParse('${j['id']}')??0,imageUrl:'${j['image_url']??j['image']??''}',title:'${j['title']??''}',subtitle:'${j['subtitle']??''}',buttonText:'${j['button_text']??''}',actionType:'${j['action_type']??'none'}',actionValue:'${j['action_value']??''}');
}
