-- ============================================
-- Listify Database Migration Script
-- Add new columns and tables for enhanced features
-- ============================================

-- Add new columns to list_items table
ALTER TABLE public.list_items 
ADD COLUMN IF NOT EXISTS quantity DECIMAL,
ADD COLUMN IF NOT EXISTS unit TEXT,
ADD COLUMN IF NOT EXISTS notes TEXT,
ADD COLUMN IF NOT EXISTS priority TEXT DEFAULT 'none',
ADD COLUMN IF NOT EXISTS due_date TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS price DECIMAL,
ADD COLUMN IF NOT EXISTS store TEXT,
ADD COLUMN IF NOT EXISTS photo_url TEXT,
ADD COLUMN IF NOT EXISTS is_favorite BOOLEAN DEFAULT FALSE;

-- Add check constraint for priority
ALTER TABLE public.list_items
DROP CONSTRAINT IF EXISTS list_items_priority_check;

ALTER TABLE public.list_items
ADD CONSTRAINT list_items_priority_check 
CHECK (priority IN ('none', 'low', 'medium', 'high'));

-- Add new columns to shopping_lists table
ALTER TABLE public.shopping_lists
ADD COLUMN IF NOT EXISTS icon TEXT,
ADD COLUMN IF NOT EXISTS color_hex TEXT,
ADD COLUMN IF NOT EXISTS due_date TIMESTAMPTZ,
ADD COLUMN IF NOT EXISTS budget DECIMAL,
ADD COLUMN IF NOT EXISTS location TEXT,
ADD COLUMN IF NOT EXISTS notes TEXT,
ADD COLUMN IF NOT EXISTS is_favorite BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS reminder_enabled BOOLEAN DEFAULT FALSE,
ADD COLUMN IF NOT EXISTS reminder_date TIMESTAMPTZ;

-- Create list_templates table
CREATE TABLE IF NOT EXISTS public.list_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    description TEXT,
    icon TEXT,
    color_hex TEXT,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create item_templates table (common items that can be quickly added)
CREATE TABLE IF NOT EXISTS public.item_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    category_id UUID REFERENCES public.categories(id) ON DELETE SET NULL,
    default_quantity DECIMAL,
    default_unit TEXT,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    is_default BOOLEAN DEFAULT FALSE,
    usage_count INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create stores table
CREATE TABLE IF NOT EXISTS public.stores (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    address TEXT,
    latitude DECIMAL,
    longitude DECIMAL,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    is_favorite BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create shopping_history table
CREATE TABLE IF NOT EXISTS public.shopping_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    list_id UUID NOT NULL REFERENCES public.shopping_lists(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    total_price DECIMAL,
    completed_at TIMESTAMPTZ DEFAULT NOW(),
    store_id UUID REFERENCES public.stores(id) ON DELETE SET NULL,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS on new tables
ALTER TABLE public.list_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.item_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stores ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shopping_history ENABLE ROW LEVEL SECURITY;

-- RLS Policies for list_templates
DROP POLICY IF EXISTS "Users can view templates" ON public.list_templates;
CREATE POLICY "Users can view templates"
    ON public.list_templates FOR SELECT
    USING (user_id IS NULL OR user_id = auth.uid() OR is_default = true);

DROP POLICY IF EXISTS "Users can create templates" ON public.list_templates;
CREATE POLICY "Users can create templates"
    ON public.list_templates FOR INSERT
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own templates" ON public.list_templates;
CREATE POLICY "Users can update own templates"
    ON public.list_templates FOR UPDATE
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own templates" ON public.list_templates;
CREATE POLICY "Users can delete own templates"
    ON public.list_templates FOR DELETE
    USING (auth.uid() = user_id);

-- RLS Policies for item_templates
DROP POLICY IF EXISTS "Users can view item templates" ON public.item_templates;
CREATE POLICY "Users can view item templates"
    ON public.item_templates FOR SELECT
    USING (user_id IS NULL OR user_id = auth.uid() OR is_default = true);

DROP POLICY IF EXISTS "Users can create item templates" ON public.item_templates;
CREATE POLICY "Users can create item templates"
    ON public.item_templates FOR INSERT
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own item templates" ON public.item_templates;
CREATE POLICY "Users can update own item templates"
    ON public.item_templates FOR UPDATE
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own item templates" ON public.item_templates;
CREATE POLICY "Users can delete own item templates"
    ON public.item_templates FOR DELETE
    USING (auth.uid() = user_id);

-- RLS Policies for stores
DROP POLICY IF EXISTS "Users can view own stores" ON public.stores;
CREATE POLICY "Users can view own stores"
    ON public.stores FOR SELECT
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can create stores" ON public.stores;
CREATE POLICY "Users can create stores"
    ON public.stores FOR INSERT
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can update own stores" ON public.stores;
CREATE POLICY "Users can update own stores"
    ON public.stores FOR UPDATE
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own stores" ON public.stores;
CREATE POLICY "Users can delete own stores"
    ON public.stores FOR DELETE
    USING (auth.uid() = user_id);

-- RLS Policies for shopping_history
DROP POLICY IF EXISTS "Users can view own shopping history" ON public.shopping_history;
CREATE POLICY "Users can view own shopping history"
    ON public.shopping_history FOR SELECT
    USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can create shopping history" ON public.shopping_history;
CREATE POLICY "Users can create shopping history"
    ON public.shopping_history FOR INSERT
    WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Users can delete own shopping history" ON public.shopping_history;
CREATE POLICY "Users can delete own shopping history"
    ON public.shopping_history FOR DELETE
    USING (auth.uid() = user_id);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_list_items_priority ON public.list_items(priority);
CREATE INDEX IF NOT EXISTS idx_list_items_is_favorite ON public.list_items(is_favorite);
CREATE INDEX IF NOT EXISTS idx_shopping_lists_is_favorite ON public.shopping_lists(is_favorite);
CREATE INDEX IF NOT EXISTS idx_item_templates_user_id ON public.item_templates(user_id);
CREATE INDEX IF NOT EXISTS idx_shopping_history_user_id ON public.shopping_history(user_id);
CREATE INDEX IF NOT EXISTS idx_shopping_history_completed_at ON public.shopping_history(completed_at DESC);

-- Create trigger for updated_at on new tables
DROP TRIGGER IF EXISTS update_list_templates_updated_at ON public.list_templates;
CREATE TRIGGER update_list_templates_updated_at 
    BEFORE UPDATE ON public.list_templates
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_item_templates_updated_at ON public.item_templates;
CREATE TRIGGER update_item_templates_updated_at 
    BEFORE UPDATE ON public.item_templates
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_stores_updated_at ON public.stores;
CREATE TRIGGER update_stores_updated_at 
    BEFORE UPDATE ON public.stores
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
