<?php

namespace App\Http\Controllers\Api\Invoice;

use App\Http\Controllers\Controller;
use App\Models\Order;
use Illuminate\Http\Request;

class InvoiceController extends Controller
{
    public function downloadPdf(Request $request, int $order)
    {
        $order = Order::where('user_id', $request->user()->id)->with('items')->findOrFail($order);
        $lines = ['INVOICE PAM E-COMMERCE', 'Order #'.$order->id, 'Status: '.$order->status,
            'Alamat: '.$order->shipping_address, 'Kurir: '.$order->courier, ''];
        foreach ($order->items as $item) {
            $lines[] = $item->product_name.' x'.$item->qty.' - Rp '.number_format($item->price * $item->qty, 0, ',', '.');
        }
        $lines[] = '';
        $lines[] = 'Subtotal: Rp '.number_format($order->subtotal, 0, ',', '.');
        $lines[] = 'Ongkir: Rp '.number_format($order->shipping_cost, 0, ',', '.');
        $lines[] = 'Total: Rp '.number_format($order->total, 0, ',', '.');

        $escape = fn (string $text) => str_replace(['\\', '(', ')'], ['\\\\', '\\(', '\\)'], iconv('UTF-8', 'ASCII//TRANSLIT//IGNORE', $text) ?: '');
        $content = "BT /F1 12 Tf 50 790 Td 16 TL\n";
        foreach ($lines as $index => $line) {
            if ($index > 0) $content .= "T*\n";
            $content .= '('.$escape($line).") Tj\n";
        }
        $content .= 'ET';
        $objects = [
            '<< /Type /Catalog /Pages 2 0 R >>',
            '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
            '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>',
            '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>',
            '<< /Length '.strlen($content).">>\nstream\n".$content."\nendstream",
        ];
        $pdf = "%PDF-1.4\n";
        $offsets = [0];
        foreach ($objects as $i => $object) {
            $offsets[] = strlen($pdf);
            $pdf .= ($i + 1)." 0 obj\n".$object."\nendobj\n";
        }
        $xref = strlen($pdf);
        $pdf .= "xref\n0 ".(count($objects) + 1)."\n0000000000 65535 f \n";
        foreach (array_slice($offsets, 1) as $offset) $pdf .= sprintf("%010d 00000 n \n", $offset);
        $pdf .= 'trailer << /Size '.(count($objects) + 1).' /Root 1 0 R >>' . "\nstartxref\n".$xref."\n%%EOF";

        return response($pdf, 200, [
            'Content-Type' => 'application/pdf',
            'Content-Disposition' => 'attachment; filename="invoice-'.$order->id.'.pdf"',
        ]);
    }
}
