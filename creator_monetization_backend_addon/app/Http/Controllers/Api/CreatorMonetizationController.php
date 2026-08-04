<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Validation\Rule;

class CreatorMonetizationController extends Controller
{
    private const REQUIRED_FOLLOWERS = 10000;
    private const REQUIRED_LIKES = 500000;

    private function userId(Request $request): int
    {
        return (int) ($request->user()?->id ?? $request->header('X-Social-User-Id'));
    }

    private function metrics(int $creatorId): array
    {
        $followers = 0;
        $likes = 0;

        if (Schema::hasTable('users')) {
            $user = DB::table('users')->where('id', $creatorId)->first();
            if ($user) {
                foreach (['followers_count', 'follower_count', 'total_followers'] as $column) {
                    if (Schema::hasColumn('users', $column)) {
                        $followers = (int) ($user->{$column} ?? 0);
                        break;
                    }
                }
                foreach (['total_like_count', 'total_likes', 'likes_count', 'like_count'] as $column) {
                    if (Schema::hasColumn('users', $column)) {
                        $likes = (int) ($user->{$column} ?? 0);
                        break;
                    }
                }
            }
        }

        if ($followers === 0) {
            foreach ([
                ['followers', 'following_id'],
                ['followers', 'user_id'],
                ['user_followers', 'following_id'],
                ['user_followers', 'user_id'],
                ['follows', 'following_id'],
            ] as [$table, $column]) {
                if (Schema::hasTable($table) && Schema::hasColumn($table, $column)) {
                    $followers = (int) DB::table($table)->where($column, $creatorId)->count();
                    if ($followers > 0) break;
                }
            }
        }

        if ($likes === 0) {
            foreach ([
                ['posts', 'user_id', 'like_count'],
                ['posts', 'user_id', 'likes_count'],
                ['reels', 'user_id', 'like_count'],
                ['reels', 'user_id', 'likes_count'],
            ] as [$table, $ownerColumn, $likesColumn]) {
                if (Schema::hasTable($table) && Schema::hasColumn($table, $ownerColumn) && Schema::hasColumn($table, $likesColumn)) {
                    $likes += (int) DB::table($table)->where($ownerColumn, $creatorId)->sum($likesColumn);
                }
            }
        }

        return [
            'followers' => $followers,
            'total_likes' => $likes,
            'required_followers' => self::REQUIRED_FOLLOWERS,
            'required_total_likes' => self::REQUIRED_LIKES,
            'meets_requirements' => $followers >= self::REQUIRED_FOLLOWERS && $likes >= self::REQUIRED_LIKES,
            'followers_progress' => min(1, $followers / self::REQUIRED_FOLLOWERS),
            'likes_progress' => min(1, $likes / self::REQUIRED_LIKES),
        ];
    }

    private function application(int $creatorId): ?object
    {
        if (! Schema::hasTable('creator_monetization_applications')) return null;
        return DB::table('creator_monetization_applications')->where('creator_id', $creatorId)->first();
    }

    private function isApproved(int $creatorId): bool
    {
        return $this->application($creatorId)?->status === 'approved';
    }

    private function assertApproved(int $creatorId): void
    {
        abort_unless($this->isApproved($creatorId), 403, 'Creator monetization has not been approved.');
    }

    public function eligibility(Request $request): JsonResponse
    {
        $creatorId = $this->userId($request);
        abort_if($creatorId < 1, 401, 'Login required.');
        $application = $this->application($creatorId);

        return response()->json([
            ...$this->metrics($creatorId),
            'application_status' => $application?->status ?? 'not_applied',
            'application' => $application,
            'monetization_enabled' => $application?->status === 'approved',
        ]);
    }

    public function apply(Request $request): JsonResponse
    {
        $creatorId = $this->userId($request);
        abort_if($creatorId < 1, 401, 'Login required.');
        $metrics = $this->metrics($creatorId);
        abort_unless($metrics['meets_requirements'], 422, 'You need 10,000 followers and 500,000 total likes before applying.');

        $existing = $this->application($creatorId);
        abort_if($existing && in_array($existing->status, ['pending', 'approved'], true), 422, 'A monetization application already exists.');

        $data = $request->validate([
            'legal_name' => 'nullable|string|max:150',
            'country' => 'nullable|string|max:100',
            'message' => 'nullable|string|max:1000',
        ]);

        DB::table('creator_monetization_applications')->updateOrInsert(
            ['creator_id' => $creatorId],
            [
                'followers_count' => $metrics['followers'],
                'total_likes' => $metrics['total_likes'],
                'legal_name' => $data['legal_name'] ?? null,
                'country' => $data['country'] ?? null,
                'message' => $data['message'] ?? null,
                'status' => 'pending',
                'admin_note' => null,
                'reviewed_by' => null,
                'reviewed_at' => null,
                'applied_at' => now(),
                'updated_at' => now(),
                'created_at' => $existing?->created_at ?? now(),
            ]
        );

        return response()->json(['message' => 'Your monetization application was submitted for review.'], 201);
    }

    public function dashboard(Request $request): JsonResponse
    {
        $creatorId = $this->userId($request);
        abort_if($creatorId < 1, 401, 'Login required.');
        $metrics = $this->metrics($creatorId);
        $application = $this->application($creatorId);
        $approved = $application?->status === 'approved';

        $base = DB::table('creator_revenue_transactions')->where('creator_id', $creatorId)->where('status', 'completed');
        $sum = fn (string $type) => (clone $base)->where('type', $type)->sum('creator_amount');
        $paid = DB::table('creator_withdrawal_requests')->where('creator_id', $creatorId)->whereIn('status', ['approved', 'paid'])->sum('amount');
        $total = (clone $base)->sum('creator_amount');

        return response()->json([
            ...$metrics,
            'application_status' => $application?->status ?? 'not_applied',
            'application' => $application,
            'monetization_enabled' => $approved,
            'total_earnings' => (float) $total,
            'available_balance' => max(0, (float) $total - (float) $paid),
            'pending_balance' => (float) DB::table('creator_revenue_transactions')->where('creator_id', $creatorId)->where('status', 'pending')->sum('creator_amount'),
            'tips_earnings' => (float) $sum('tip'),
            'donation_earnings' => (float) $sum('donation'),
            'premium_earnings' => (float) $sum('premium_content'),
            'premium_content_count' => DB::table('creator_premium_contents')->where('creator_id', $creatorId)->where('active', true)->count(),
            'transactions' => DB::table('creator_revenue_transactions')->where('creator_id', $creatorId)->latest()->limit(20)->get(),
        ]);
    }

    public function transactions(Request $request): JsonResponse
    {
        $creatorId = $this->userId($request);
        abort_if($creatorId < 1, 401, 'Login required.');
        $this->assertApproved($creatorId);
        return response()->json(['transactions' => DB::table('creator_revenue_transactions')->where('creator_id', $creatorId)->latest()->paginate(30)]);
    }

    public function support(Request $request): JsonResponse
    {
        $supporterId = $this->userId($request);
        abort_if($supporterId < 1, 401, 'Login required.');
        $data = $request->validate([
            'creator_id' => ['required', 'integer', 'min:1', Rule::notIn([$supporterId])],
            'amount' => 'required|numeric|min:0.50|max:10000',
            'type' => ['required', Rule::in(['tip', 'donation'])],
            'message' => 'nullable|string|max:160',
            'payment_reference' => 'nullable|string|max:190',
        ]);
        abort_unless($this->isApproved((int) $data['creator_id']), 403, 'This creator is not monetized yet.');

        $feeRate = (float) config('creator_monetization.platform_fee_percent', 10);
        $gross = round((float) $data['amount'], 2);
        $fee = round($gross * $feeRate / 100, 2);
        $id = DB::table('creator_revenue_transactions')->insertGetId([
            'creator_id' => $data['creator_id'], 'supporter_id' => $supporterId, 'type' => $data['type'],
            'gross_amount' => $gross, 'platform_fee' => $fee, 'creator_amount' => $gross - $fee,
            'currency' => 'USD', 'status' => empty($data['payment_reference']) ? 'pending' : 'completed',
            'payment_reference' => $data['payment_reference'] ?? null, 'message' => $data['message'] ?? null,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        return response()->json(['message' => 'Support payment created.', 'transaction_id' => $id], 201);
    }

    public function premiumContent(Request $request): JsonResponse
    {
        $creatorId = $this->userId($request);
        abort_if($creatorId < 1, 401, 'Login required.');
        $this->assertApproved($creatorId);
        $data = $request->validate([
            'content_type' => ['required', Rule::in(['feed', 'reel', 'music', 'video'])],
            'content_id' => 'required|integer|min:1', 'is_premium' => 'required|boolean',
            'unlock_price' => 'nullable|numeric|min:0.50|max:10000',
        ]);
        DB::table('creator_premium_contents')->updateOrInsert(
            ['content_type' => $data['content_type'], 'content_id' => $data['content_id']],
            ['creator_id' => $creatorId, 'unlock_price' => $data['unlock_price'] ?? 0,
             'active' => (bool) $data['is_premium'], 'created_at' => now(), 'updated_at' => now()]
        );
        return response()->json(['message' => 'Premium content updated.']);
    }

    public function withdrawal(Request $request): JsonResponse
    {
        $creatorId = $this->userId($request);
        abort_if($creatorId < 1, 401, 'Login required.');
        $this->assertApproved($creatorId);
        $data = $request->validate(['amount' => 'required|numeric|min:10']);
        $total = DB::table('creator_revenue_transactions')->where('creator_id', $creatorId)->where('status', 'completed')->sum('creator_amount');
        $reserved = DB::table('creator_withdrawal_requests')->where('creator_id', $creatorId)->whereIn('status', ['pending', 'approved', 'paid'])->sum('amount');
        abort_if((float) $data['amount'] > ((float) $total - (float) $reserved), 422, 'Insufficient balance.');
        DB::table('creator_withdrawal_requests')->insert([
            'creator_id' => $creatorId, 'amount' => $data['amount'], 'currency' => 'USD',
            'status' => 'pending', 'created_at' => now(), 'updated_at' => now(),
        ]);
        return response()->json(['message' => 'Withdrawal request submitted.'], 201);
    }
}
