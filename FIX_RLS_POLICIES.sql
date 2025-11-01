-- ============================================
-- Fix RLS Infinite Recursion Issue
-- Run this in Supabase SQL Editor to fix the policies
-- ============================================

-- First, create a SECURITY DEFINER function to check list ownership
-- This bypasses RLS to avoid recursion
CREATE OR REPLACE FUNCTION public.is_list_owner(list_id_param UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
STABLE
SET search_path = public
AS $$
    SELECT EXISTS (
        SELECT 1 
        FROM public.shopping_lists 
        WHERE id = list_id_param 
        AND created_by = auth.uid()
    );
$$;

-- Drop the problematic policies
DROP POLICY IF EXISTS "Users can view shares for accessible lists" ON public.list_shares;
DROP POLICY IF EXISTS "List owners can create shares" ON public.list_shares;
DROP POLICY IF EXISTS "List owners can delete shares" ON public.list_shares;

-- Recreate list_shares policies using the function to avoid recursion
CREATE POLICY "Users can view shares for accessible lists"
    ON public.list_shares FOR SELECT
    USING (
        user_id = auth.uid() 
        OR public.is_list_owner(list_id)
    );

CREATE POLICY "List owners can create shares"
    ON public.list_shares FOR INSERT
    WITH CHECK (public.is_list_owner(list_id));

CREATE POLICY "List owners can delete shares"
    ON public.list_shares FOR DELETE
    USING (
        public.is_list_owner(list_id) 
        OR user_id = auth.uid() -- Users can remove themselves from shared lists
    );

-- Grant execute permission on the function to authenticated users
GRANT EXECUTE ON FUNCTION public.is_list_owner(UUID) TO authenticated;
