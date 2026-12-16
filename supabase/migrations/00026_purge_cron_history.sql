-- pg_cron logs every run to cron.job_run_details and never prunes it.
-- With send-notifications every 2 min, by Dec 2026 each project held ~263k rows
-- (~190 MB): over a third of the free-tier 500 MB database cap, and the top
-- source of disk writes. Keep 7 days of history.
--
-- The one-time space reclaim (VACUUM FULL on cron.job_run_details and
-- net._http_response) can't run inside a migration's transaction; run it by hand.

do $$
begin
  perform cron.unschedule('purge_cron_history');
exception when others then
  null;
end $$;

select cron.schedule(
  'purge_cron_history',
  '30 4 * * *',
  $$delete from cron.job_run_details where start_time < now() - interval '7 days'$$
);
