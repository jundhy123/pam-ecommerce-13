<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Product;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ProductCatalogTest extends TestCase
{
    use RefreshDatabase;

    public function test_category_and_product_can_be_created(): void
    {
        $category = $this->postJson('/api/v1/categories', [
            'name' => 'Kaos',
        ])->assertCreated()->json();

        $this->postJson('/api/v1/products', [
            'category_id' => $category['id'],
            'name' => 'Kaos Oversize',
            'description' => 'Kaos katun',
            'price' => 85000,
            'stock' => 12,
            'weight' => 250,
            'size' => 'M',
            'color' => 'Hitam',
        ])->assertCreated()->assertJsonPath('stock', 12);

        $this->assertDatabaseHas('products', ['name' => 'Kaos Oversize', 'size' => 'M']);
    }

    public function test_catalog_filters_products_and_returns_details(): void
    {
        $category = Category::create(['name' => 'Kaos']);
        $product = Product::create([
            'category_id' => $category->id, 'name' => 'Kaos Oversize',
            'description' => 'Katun', 'price' => 85000, 'stock' => 12,
            'weight' => 250, 'size' => 'M', 'color' => 'Hitam',
        ]);
        Product::create([
            'category_id' => $category->id, 'name' => 'Kaos Basic',
            'description' => 'Katun', 'price' => 50000, 'stock' => 4,
            'weight' => 200, 'size' => 'L', 'color' => 'Putih',
        ]);

        $this->getJson('/api/v1/catalog/products?size=M&max_price=90000')
            ->assertOk()->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $product->id);
        $this->getJson("/api/v1/catalog/products/{$product->id}")
            ->assertOk()->assertJsonPath('size', 'M')
            ->assertJsonStructure(['category', 'reviews', 'reviews_avg_rating']);
    }

    public function test_category_with_products_cannot_be_deleted(): void
    {
        $category = Category::create(['name' => 'Hoodie']);
        Product::create([
            'category_id' => $category->id, 'name' => 'Hoodie',
            'description' => 'Fleece', 'price' => 150000, 'stock' => 3,
            'weight' => 600, 'size' => 'L', 'color' => 'Abu-abu',
        ]);
        $this->deleteJson("/api/v1/categories/{$category->id}")->assertStatus(409);
        $this->assertDatabaseHas('categories', ['id' => $category->id]);
    }
}
