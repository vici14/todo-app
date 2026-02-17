/// Supabase configuration.
/// Replace these values with your Supabase project credentials.
///
/// To set up Supabase:
/// 1. Create a project at https://supabase.com
/// 2. Create a 'todos' table with the following schema:
///    ```sql
///    CREATE TABLE todos (
///      id UUID PRIMARY KEY,
///      title TEXT NOT NULL,
///      description TEXT,
///      is_completed BOOLEAN DEFAULT FALSE,
///      priority INTEGER DEFAULT 1,
///      created_at TIMESTAMPTZ NOT NULL,
///      due_date TIMESTAMPTZ,
///      updated_at TIMESTAMPTZ NOT NULL
///    );
///
///    -- Enable Row Level Security
///    ALTER TABLE todos ENABLE ROW LEVEL SECURITY;
///
///    -- Allow all operations for now (add auth policies later)
///    CREATE POLICY "Allow all" ON todos FOR ALL USING (true);
///
///    -- Enable realtime
///    ALTER PUBLICATION supabase_realtime ADD TABLE todos;
///    ```
/// 3. Copy your project URL and anon key from Settings > API
class SupabaseConfig {
  static const String url = '';
  static const String anonKey = '';

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
