import { NextResponse } from "next/server";
import { createServerClient } from "@/lib/supabase/server";

export async function GET() {
  try {
    const supabase = createServerClient();

    const { data, error } = await supabase
      .from("properties")
      .select(
        "property_id, address, city, state, price, bedrooms, bathrooms, square_feet, amenities"
      )
      .eq("is_approved", true);

    if (error) {
      return NextResponse.json(
        { error: "Could not load properties" },
        { status: 500 }
      );
    }

    return NextResponse.json(data);
  } catch {
    return NextResponse.json(
      { error: "Something went wrong" },
      { status: 500 }
    );
  }
}
export async function POST(request: Request) {
  try {
    const { z } = await import("zod");

    const schema = z.object({
      address: z.string().trim().min(1).max(200),
      city: z.string().trim().min(1).max(100),
      state: z.string().regex(/^[A-Z]{2}$/),
      zip_code: z.string().regex(/^\d{5}$/),
      price: z.number().positive().max(9999999999),
      bedrooms: z.number().int().min(0).max(100),
      bathrooms: z.number().min(0).max(99),
      square_feet: z.number().int().positive().max(1000000),
      amenities: z.array(z.string().max(100)).max(20).default([]),
    }).strict();

    const token = request.headers
      .get("authorization")
      ?.match(/^Bearer (.+)$/i)?.[1];

    if (!token) {
      return NextResponse.json(
        { error: "Unauthorized" },
        { status: 401 }
      );
    }

    const { createClient } = await import("@supabase/supabase-js");

    const supabase = createClient(
      process.env.NEXT_PUBLIC_SUPABASE_URL!,
      process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY!,
      {
        global: {
          headers: {
            Authorization: `Bearer ${token}`,
          },
        },
        auth: {
          persistSession: false,
          autoRefreshToken: false,
        },
      }
    );

    const { data: { user }, error: authError } =
      await supabase.auth.getUser(token);

    if (authError || !user) {
      return NextResponse.json(
        { error: "Unauthorized" },
        { status: 401 }
      );
    }

    const body = await request.json().catch(() => null);
    const result = schema.safeParse(body);

    if (!result.success) {
      return NextResponse.json(
        { error: "Invalid property data" },
        { status: 400 }
      );
    }

    const { error } = await supabase
      .from("properties")
      .insert({
        ...result.data,
        owner_id: user.id,
        is_approved: false,
      });

    if (error) {
      return NextResponse.json(
        { error: "Could not create property" },
        { status: error.code === "42501" ? 403 : 400 }
      );
    }

    return NextResponse.json(
      { message: "Property created successfully" },
      { status: 201 }
    );
  } catch {
    return NextResponse.json(
      { error: "Something went wrong" },
      { status: 500 }
    );
  }
}