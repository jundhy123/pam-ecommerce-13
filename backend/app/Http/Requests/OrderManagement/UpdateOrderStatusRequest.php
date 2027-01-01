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
            'status' => ['required', Rule::in(['Diproses', 'Dikirim', 'Selesai', 'Dibatalkan'])],
            'tracking_number' => ['required_if:status,Dikirim', 'nullable', 'string', 'max:100'],
        ];
    }

    public function messages(): array
    {
        return [
            'tracking_number.required_if' => 'Nomor resi wajib diisi saat status Dikirim.',
        ];
    }
}