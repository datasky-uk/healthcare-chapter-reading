-- Record when a reader set a paper's link, for the "accessed" date of online sources. Safe to re-run.
alter table papers add column if not exists link_override_at timestamptz;

create or replace function set_paper_link(p_paper_id text, p_url text) returns void
language plpgsql security definer set search_path = public as $$
declare
  cleaned text := nullif(trim(p_url), '');
begin
  if auth.uid() is null or not exists (select 1 from readers where user_id = auth.uid()) then
    raise exception 'Only readers can set a link';
  end if;
  update papers
     set link_override = cleaned,
         link_override_by = case when cleaned is null then null else auth.uid() end,
         link_override_at = case when cleaned is null then null else now() end
   where id = p_paper_id;
  if not found then
    raise exception 'No such paper';
  end if;
end $$;
revoke all on function set_paper_link(text, text) from public, anon;
grant execute on function set_paper_link(text, text) to authenticated;
