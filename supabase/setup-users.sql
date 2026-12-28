-- Run this AFTER creating the four users in Supabase Authentication → Users.
-- The login emails are username@debtquest.local. Turn OFF email confirmation
-- because these are username-only aliases, not mailboxes.
-- This script links their Auth UUIDs to Debt Quest profiles and assigns Eyyub as the ONLY admin.

insert into public.profiles (user_id, username, display_name, role, country_code, avatar_emoji, must_change_password)
select id, 'eyyub', 'Eyyub', 'admin', 'AZ', '😎', true
from auth.users where lower(email) = 'eyyub@debtquest.local'
on conflict (user_id) do update set username='eyyub', display_name='Eyyub', role='admin', country_code='AZ', avatar_emoji='😎', must_change_password=true;

insert into public.profiles (user_id, username, display_name, role, country_code, avatar_emoji, must_change_password)
select id, 'tung', 'Tung', 'member', 'VN', '😛', true
from auth.users where lower(email) = 'tung@debtquest.local'
on conflict (user_id) do update set username='tung', display_name='Tung', role='member', country_code='VN', avatar_emoji='😛', must_change_password=true;

insert into public.profiles (user_id, username, display_name, role, country_code, avatar_emoji, must_change_password)
select id, 'uncle', 'Uncle', 'member', 'BD', '🧔', true
from auth.users where lower(email) = 'uncle@debtquest.local'
on conflict (user_id) do update set username='uncle', display_name='Uncle', role='member', country_code='BD', avatar_emoji='🧔', must_change_password=true;

insert into public.profiles (user_id, username, display_name, role, country_code, avatar_emoji, must_change_password)
select id, 'time', 'Time', 'member', 'TH', '🥺', true
from auth.users where lower(email) = 'time@debtquest.local'
on conflict (user_id) do update set username='time', display_name='Time', role='member', country_code='TH', avatar_emoji='🥺', must_change_password=true;

-- Check the results: expect four rows, and only Eyyub should have role = admin.
select username, display_name, role, country_code, user_id from public.profiles order by username;
