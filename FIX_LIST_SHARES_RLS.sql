-- ============================================
-- Fix RLS Policy for list_shares to allow users to join lists
-- This allows users to insert themselves into list_shares when joining via share code
-- ============================================

-- First, create a SECURITY DEFINER function to check if list exists and is joinable
CREATE OR REPLACE FUNCTION public.can_join_list(list_id_param UUID)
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
        AND created_by != auth.uid() -- Can't join your own list
        AND is_archived = false
    );
$$;

-- Drop the old restrictive policy
DROP POLICY IF EXISTS "List owners can create shares" ON public.list_shares;

-- Create a new policy that allows:
-- 1. List owners to add others (for manual sharing)
-- 2. Users to add themselves when joining via share code
CREATE POLICY "Users can join lists or owners can share"
    ON public.list_shares FOR INSERT
    WITH CHECK (
        -- Option 1: List owner is adding someone else
        (public.is_list_owner(list_id) AND user_id != auth.uid())
        OR
        -- Option 2: User is joining themselves (must be a valid list, not their own)
        (user_id = auth.uid() AND public.can_join_list(list_id))
    );

-- Grant execute permission on the function to authenticated users
GRANT EXECUTE ON FUNCTION public.can_join_list(UUID) TO authenticated;

