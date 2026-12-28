-- Optional: run AFTER setup-users.sql to add the five transactions in your screenshot.
-- Run only once to avoid duplicate sample transactions.
insert into public.debts (debtor_user_id, creditor_user_id, amount, currency, item, reason, paid, created_by)
select debtor.user_id, creditor.user_id, seed.amount, 'CNY', seed.item, seed.reason, false, admin.user_id
from (values
  ('uncle','eyyub',68.00,'Robot+agent','Robot+agent'),
  ('tung','eyyub',104.00,'trashcan+robot+agent','trashcan+robot+agent'),
  ('time','eyyub',104.00,'trashcan+robot+agent','trashcan+robot+agent'),
  ('uncle','time',864.00,'robot','paid 100 in cash already'),
  ('eyyub','time',964.20,'robot','robot')
) as seed(debtor_username,creditor_username,amount,item,reason)
join public.profiles debtor on debtor.username=seed.debtor_username
join public.profiles creditor on creditor.username=seed.creditor_username
join public.profiles admin on admin.username='eyyub' and admin.role='admin'
where not exists (
  select 1 from public.debts d
  where d.debtor_user_id=debtor.user_id and d.creditor_user_id=creditor.user_id
    and d.amount=seed.amount and d.currency='CNY' and d.item=seed.item and d.reason=seed.reason
);
