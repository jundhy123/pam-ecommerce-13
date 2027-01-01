<?php

namespace App\Http\Controllers\Api\OrderManagement;

use App\Http\Controllers\Controller;
use App\Http\Requests\OrderManagement\UpdateOrderStatusRequest;
use App\Http\Resources\OrderManagement\OrderResource;
use App\Services\OrderManagement\OrderManagementService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class OrderManagementController extends Controller
{
    public function __construct(private OrderManagementService $service)
    {
    }

    public function index(Request $request): AnonymousResourceCollection
    {
        $orders = $this->service->list($request->query('status'));

        return OrderResource::collection($orders);
    }

    public function show(int $id): OrderResource
    {
        return new OrderResource($this->service->find($id));
    }

    public function updateStatus(UpdateOrderStatusRequest $request, int $id): OrderResource
    {
        $order = $this->service->updateStatus(
            $id,
            $request->validated('status'),
            $request->validated('tracking_number')
        );

        return new OrderResource($order);
    }
}