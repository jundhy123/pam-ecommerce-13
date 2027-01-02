<?php

namespace App\Http\Requests\OrderHistory;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class ListOrdersRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'status' => [
                'nullable',
                Rule::in([
                    'Menunggu Pembayaran',
                    'Menunggu Verifikasi',
                    'Diproses',
                    'Dikirim',
                    'Selesai',
                    'Dibatalkan',
                ]),
            ],
        ];
    }
}