<?php

namespace App\Http\Controllers\Api\Invoice;

use App\Http\Controllers\Controller;
use App\Services\Invoice\InvoiceService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class InvoiceController extends Controller
{
    public function __construct(private InvoiceService $service)
    {
    }

    public function show(Request $request, int $orderId): JsonResponse
    {
        return response()->json([
            'data' => $this->service->build($request->user(), $orderId),
        ]);
    }
}