"use client";

import { useEffect, useState } from "react";

type Property = {
  property_id: string;
  address: string;
  city: string;
  state: string;
  price: number;
  bedrooms: number;
  bathrooms: number;
  square_feet: number;
  amenities: string[];
};

export default function Home() {
  const [properties, setProperties] = useState<Property[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    fetch("/api/listings")
      .then((res) => {
        if (!res.ok) throw new Error("Could not load properties");
        return res.json();
      })
      .then(setProperties)
      .catch(() => setError("Unable to load properties."))
      .finally(() => setLoading(false));
  }, []);

  return (
    <main className="min-h-screen bg-gray-100 text-gray-900">
      <header className="bg-green-900 text-white p-10">
        <h1 className="text-4xl font-bold">
          Neighborhood Listing Platform
        </h1>
        <p className="mt-3">Team A — Aster | Lab 5</p>
        <p className="mt-2">
          Explore available properties in your neighborhood.
        </p>
      </header>

      <section className="max-w-6xl mx-auto p-8">
        <h2 className="text-2xl font-bold mb-6">
          Available Properties
        </h2>

        {loading && <p role="status">Loading properties...</p>}

        {error && <p role="alert" className="text-red-600">{error}</p>}

        {!loading && !error && properties.length === 0 && (
          <p>No properties available.</p>
        )}

        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          {properties.map((property) => (
            <article
              key={property.property_id}
              className="bg-white rounded-xl shadow-md p-6 border"
            >
              <span className="text-green-700 font-semibold">
                Approved Listing
              </span>

              <h3 className="text-2xl font-bold mt-3">
                {property.address}
              </h3>

              <p className="text-gray-500">
                {property.city}, {property.state}
              </p>

              <p className="text-3xl font-bold text-green-800 mt-4">
                ${Number(property.price).toLocaleString("en-US")}
              </p>

              <p className="mt-4">
                {property.bedrooms} Beds | {property.bathrooms} Baths
              </p>

              <p>{property.square_feet} sq. ft.</p>

              <p className="mt-4 text-gray-600">
                Amenities: {property.amenities.join(", ")}
              </p>
            </article>
          ))}
        </div>
      </section>

      <footer className="bg-green-900 text-white text-center p-6">
        Lab 5 | PostgreSQL, Supabase & Row-Level Security
      </footer>
    </main>
  );
}