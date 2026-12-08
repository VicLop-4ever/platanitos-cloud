CREATE TABLE IF NOT EXISTS productos (
  id SERIAL PRIMARY KEY,
  nombre VARCHAR(100),
  precio NUMERIC(10,2)
);
INSERT INTO productos (nombre, precio) VALUES
  ('Zapatillas urbanas', 189.90),
  ('Botines de cuero', 249.90),
  ('Sandalias de verano', 99.90),
  ('Zapatos formales', 219.90);
