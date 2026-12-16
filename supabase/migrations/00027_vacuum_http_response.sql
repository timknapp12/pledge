-- pg_net deletes net._http_response rows after 6 hours, but autovacuum rarely
-- visits the table, so the freed space was never reused: by Dec 2026 it held
-- 181 live rows in 135 MB. A nightly plain VACUUM marks that space reusable
-- (no table lock, unlike VACUUM FULL), so the table stops growing.

do $$
begin
  perform cron.unschedule('vacuum_http_response');
exception when others then
  null;
end $$;

select cron.schedule(
  'vacuum_http_response',
  '45 4 * * *',
  $$vacuum net._http_response$$
);
