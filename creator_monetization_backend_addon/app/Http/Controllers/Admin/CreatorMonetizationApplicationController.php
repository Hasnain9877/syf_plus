<?php
namespace App\Http\Controllers\Admin;
use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;
class CreatorMonetizationApplicationController extends Controller {
 public function index(Request $request) { $query=DB::table('creator_monetization_applications')->latest('applied_at'); if($request->filled('status'))$query->where('status',$request->status); return view('admin.creator-monetization.applications',['applications'=>$query->paginate(30)->withQueryString()]); }
 public function update(Request $request,int $id) { $data=$request->validate(['status'=>['required',Rule::in(['approved','rejected','suspended'])],'admin_note'=>'nullable|string|max:2000']); DB::table('creator_monetization_applications')->where('id',$id)->update([...$data,'reviewed_by'=>$request->user()?->id,'reviewed_at'=>now(),'updated_at'=>now()]); return back()->with('success','Monetization application updated.'); }
}
