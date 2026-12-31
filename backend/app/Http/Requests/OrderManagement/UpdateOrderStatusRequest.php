<?php

namespace App\Http\Requests\OrderManagement;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateOrderStatusRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'status' => ['required', Rule::in(['diproses', 'dikirim', 'selesai', 'dibatalkan'])],
            'tracking_number' => ['required_if:status,dikirim', 'nullable', 'string', 'max:100'],
        ];
    }

    public function messages(): array
    {
        return [
            'tracking_number.required_if' => 'Nomor resi wajib diisi saat status dikirim.',
        ];
    }
}