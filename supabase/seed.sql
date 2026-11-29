INSERT INTO public.properties
(address, city, state, zip_code, price, bedrooms,
 bathrooms, square_feet, amenities, is_approved)
VALUES
('100 Example Street', 'Torrance', 'CA', '90501',
 650000, 3, 2, 1500, ARRAY['Garage', 'Garden'], true),

('200 Sample Avenue', 'Los Angeles', 'CA', '90001',
 850000, 4, 3, 2200, ARRAY['Pool', 'Garage'], true),

('300 Demo Drive', 'Long Beach', 'CA', '90802',
 550000, 2, 2, 1200, ARRAY['Balcony'], true),

('400 Example Lane', 'Carson', 'CA', '90745',
 720000, 3, 2, 1800, ARRAY['Garden'], true),

('500 Test Court', 'Gardena', 'CA', '90247',
 480000, 2, 1, 950, ARRAY['Parking'], false);

INSERT INTO public.sponsors
(business_name, description, is_active)
VALUES
('Aster Coffee', 'Local coffee shop', true),
('Neighborhood Fitness', 'Local fitness center', true),
('Demo Furniture', 'Local furniture store', false);