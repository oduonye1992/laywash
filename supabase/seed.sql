-- Sample services for development check-ins.
INSERT INTO public.services (id, name, description, base_price, category, estimated_duration)
VALUES
    ('f28502e2-9682-4bbb-92da-40c79db1d0df', 'Demo exterior wash', 'Sample exterior cleaning service', 3000, 'exterior', 25),
    ('45a41f71-c560-44f6-a339-6c579e47c714', 'Demo interior vacuum', 'Sample interior cleaning service', 2000, 'vacuum', 15)
ON CONFLICT (id) DO NOTHING;
