-- ============================================
-- Listify Supabase Database Schema
-- Copy and paste this entire script into Supabase SQL Editor
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Users table (extends Supabase auth.users)
CREATE TABLE IF NOT EXISTS public.user_profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    display_name TEXT NOT NULL,
    email TEXT NOT NULL,
    profile_picture_url TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Shopping lists table
CREATE TABLE IF NOT EXISTS public.shopping_lists (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    created_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    share_code TEXT UNIQUE NOT NULL DEFAULT uuid_generate_v4()::TEXT,
    is_archived BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Categories table (needs to be created before list_items)
CREATE TABLE IF NOT EXISTS public.categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    color_hex TEXT DEFAULT '#007AFF',
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- List items table
CREATE TABLE IF NOT EXISTS public.list_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    list_id UUID NOT NULL REFERENCES public.shopping_lists(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    category_id UUID REFERENCES public.categories(id) ON DELETE SET NULL,
    is_checked BOOLEAN DEFAULT FALSE,
    added_by UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    checked_at TIMESTAMPTZ,
    added_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- List shares table (for sharing lists with other users)
CREATE TABLE IF NOT EXISTS public.list_shares (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    list_id UUID NOT NULL REFERENCES public.shopping_lists(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(list_id, user_id)
);

-- List invites table
CREATE TABLE IF NOT EXISTS public.list_invites (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    list_id UUID NOT NULL REFERENCES public.shopping_lists(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    recipient_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'declined')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(list_id, recipient_id)
);

-- ============================================
-- Row Level Security (RLS) Policies
-- ============================================

-- Enable RLS on all tables
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shopping_lists ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.list_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.list_shares ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.list_invites ENABLE ROW LEVEL SECURITY;

-- Drop existing policies if they exist (for re-running script)
DROP POLICY IF EXISTS "Users can view all profiles" ON public.user_profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON public.user_profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON public.user_profiles;

DROP POLICY IF EXISTS "Users can view own lists" ON public.shopping_lists;
DROP POLICY IF EXISTS "Users can create lists" ON public.shopping_lists;
DROP POLICY IF EXISTS "Users can update own lists or shared lists" ON public.shopping_lists;
DROP POLICY IF EXISTS "Users can delete own lists" ON public.shopping_lists;

DROP POLICY IF EXISTS "Users can view items in accessible lists" ON public.list_items;
DROP POLICY IF EXISTS "Users can insert items in accessible lists" ON public.list_items;
DROP POLICY IF EXISTS "Users can update items in accessible lists" ON public.list_items;
DROP POLICY IF EXISTS "Users can delete items in accessible lists" ON public.list_items;

DROP POLICY IF EXISTS "Users can view all categories" ON public.categories;
DROP POLICY IF EXISTS "Users can create own categories" ON public.categories;
DROP POLICY IF EXISTS "Users can update own categories" ON public.categories;
DROP POLICY IF EXISTS "Users can delete own categories" ON public.categories;

DROP POLICY IF EXISTS "Users can view shares for accessible lists" ON public.list_shares;
DROP POLICY IF EXISTS "List owners can create shares" ON public.list_shares;
DROP POLICY IF EXISTS "List owners can delete shares" ON public.list_shares;

DROP POLICY IF EXISTS "Users can view own invites" ON public.list_invites;
DROP POLICY IF EXISTS "Users can create invites" ON public.list_invites;
DROP POLICY IF EXISTS "Recipients can update invite status" ON public.list_invites;

-- User profiles policies
CREATE POLICY "Users can view all profiles"
    ON public.user_profiles FOR SELECT
    USING (true);

CREATE POLICY "Users can update own profile"
    ON public.user_profiles FOR UPDATE
    USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
    ON public.user_profiles FOR INSERT
    WITH CHECK (auth.uid() = id);

-- Shopping lists policies
CREATE POLICY "Users can view own lists"
    ON public.shopping_lists FOR SELECT
    USING (auth.uid() = created_by OR 
           EXISTS (SELECT 1 FROM public.list_shares WHERE list_id = shopping_lists.id AND user_id = auth.uid()));

CREATE POLICY "Users can create lists"
    ON public.shopping_lists FOR INSERT
    WITH CHECK (auth.uid() = created_by);

CREATE POLICY "Users can update own lists or shared lists"
    ON public.shopping_lists FOR UPDATE
    USING (auth.uid() = created_by OR 
           EXISTS (SELECT 1 FROM public.list_shares WHERE list_id = shopping_lists.id AND user_id = auth.uid()));

CREATE POLICY "Users can delete own lists"
    ON public.shopping_lists FOR DELETE
    USING (auth.uid() = created_by);

-- List items policies
CREATE POLICY "Users can view items in accessible lists"
    ON public.list_items FOR SELECT
    USING (
        EXISTS (SELECT 1 FROM public.shopping_lists 
                WHERE id = list_items.list_id 
                AND (created_by = auth.uid() OR 
                     EXISTS (SELECT 1 FROM public.list_shares WHERE list_id = shopping_lists.id AND user_id = auth.uid())))
    );

CREATE POLICY "Users can insert items in accessible lists"
    ON public.list_items FOR INSERT
    WITH CHECK (
        EXISTS (SELECT 1 FROM public.shopping_lists 
                WHERE id = list_items.list_id 
                AND (created_by = auth.uid() OR 
                     EXISTS (SELECT 1 FROM public.list_shares WHERE list_id = shopping_lists.id AND user_id = auth.uid())))
    );

CREATE POLICY "Users can update items in accessible lists"
    ON public.list_items FOR UPDATE
    USING (
        EXISTS (SELECT 1 FROM public.shopping_lists 
                WHERE id = list_items.list_id 
                AND (created_by = auth.uid() OR 
                     EXISTS (SELECT 1 FROM public.list_shares WHERE list_id = shopping_lists.id AND user_id = auth.uid())))
    );

CREATE POLICY "Users can delete items in accessible lists"
    ON public.list_items FOR DELETE
    USING (
        EXISTS (SELECT 1 FROM public.shopping_lists 
                WHERE id = list_items.list_id 
                AND (created_by = auth.uid() OR 
                     EXISTS (SELECT 1 FROM public.list_shares WHERE list_id = shopping_lists.id AND user_id = auth.uid())))
    );

-- Categories policies
CREATE POLICY "Users can view all categories"
    ON public.categories FOR SELECT
    USING (user_id IS NULL OR user_id = auth.uid());

CREATE POLICY "Users can create own categories"
    ON public.categories FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own categories"
    ON public.categories FOR UPDATE
    USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own categories"
    ON public.categories FOR DELETE
    USING (auth.uid() = user_id);

-- List shares policies
-- Note: Using subquery instead of EXISTS to avoid RLS recursion issues
CREATE POLICY "Users can view shares for accessible lists"
    ON public.list_shares FOR SELECT
    USING (
        user_id = auth.uid() 
        OR list_id IN (
            SELECT id FROM public.shopping_lists WHERE created_by = auth.uid()
        )
    );

CREATE POLICY "List owners can create shares"
    ON public.list_shares FOR INSERT
    WITH CHECK (
        list_id IN (
            SELECT id FROM public.shopping_lists WHERE created_by = auth.uid()
        )
    );

CREATE POLICY "List owners can delete shares"
    ON public.list_shares FOR DELETE
    USING (
        list_id IN (
            SELECT id FROM public.shopping_lists WHERE created_by = auth.uid()
        )
        OR user_id = auth.uid() -- Users can remove themselves from shared lists
    );

-- List invites policies
CREATE POLICY "Users can view own invites"
    ON public.list_invites FOR SELECT
    USING (sender_id = auth.uid() OR recipient_id = auth.uid());

CREATE POLICY "Users can create invites"
    ON public.list_invites FOR INSERT
    WITH CHECK (sender_id = auth.uid());

CREATE POLICY "Recipients can update invite status"
    ON public.list_invites FOR UPDATE
    USING (recipient_id = auth.uid());

-- ============================================
-- Functions and Triggers
-- ============================================

-- Function for automatic updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for automatic updated_at
DROP TRIGGER IF EXISTS update_user_profiles_updated_at ON public.user_profiles;
CREATE TRIGGER update_user_profiles_updated_at 
    BEFORE UPDATE ON public.user_profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_shopping_lists_updated_at ON public.shopping_lists;
CREATE TRIGGER update_shopping_lists_updated_at 
    BEFORE UPDATE ON public.shopping_lists
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- Helper Functions
-- ============================================

-- Function to get user's lists (created + shared)
CREATE OR REPLACE FUNCTION get_user_lists(user_uuid UUID)
RETURNS TABLE (
    id UUID,
    name TEXT,
    created_by UUID,
    share_code TEXT,
    is_archived BOOLEAN,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ
) AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT sl.id, sl.name, sl.created_by, sl.share_code, sl.is_archived, sl.created_at, sl.updated_at
    FROM public.shopping_lists sl
    WHERE sl.created_by = user_uuid
       OR EXISTS (SELECT 1 FROM public.list_shares ls WHERE ls.list_id = sl.id AND ls.user_id = user_uuid)
    ORDER BY sl.updated_at DESC;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================
-- Trigger to Auto-create User Profile
-- ============================================

-- Function to automatically create user profile when user signs up
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.user_profiles (id, display_name, email)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'display_name', NEW.email, 'User'),
        COALESCE(NEW.email, '')
    )
    ON CONFLICT (id) DO NOTHING;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger on auth.users insert
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

