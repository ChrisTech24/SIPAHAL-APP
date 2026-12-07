<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Area;
use Illuminate\Http\Request;

class AreaController extends Controller
{
    public function index(Request $request)
    {
        return response()->json([
            'data' => Area::query()
                ->orderBy('city')
                ->orderBy('district')
                ->get()
                ->map(fn (Area $area) => [
                    'id' => $area->id,
                    'name' => $area->name,
                    'city' => $area->city,
                    'district' => $area->district,
                ])
                ->values(),
        ]);
    }
}
