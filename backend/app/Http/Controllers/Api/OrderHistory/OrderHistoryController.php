<?php

namespace App\Http\Controllers\Api\OrderHistory;

use App\Http\Controllers\Controller;
use App\Http\Requests\OrderHistory\ListOrdersRequest;
use App\Http\Resources\OrderHistory\OrderHistoryResource;
use App\Services\OrderHistory\OrderHistoryService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class OrderHistoryController extends Controller
{
    public function __construct(private OrderHistoryService $service)
    {
    }

    public function index(ListOrdersRequest $request): AnonymousResourceCollection
    {
        $orders = $this->service->list(
            $request->user()->id,
            $request->validated('status')
        );

        return OrderHistoryResource::collection($orders);
    }

    public function show(Request $request, int $id): OrderHistoryResource
    {
        return new OrderHistoryResource(
            $this->service->find($request->user()->id, $id)
        );
    }

    public function confirmReceived(Request $request, int $id): OrderHistoryResource
    {
        return new OrderHistoryResource(
            $this->service->confirmReceived($request->user()->id, $id)
        );
    }
}