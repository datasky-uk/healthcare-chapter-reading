-- Any reader can replace a paper's links with one link that works (for example when the
-- publisher's site is down or the stored link is wrong). Safe to re-run.
alter table papers add column if not exists link_override text;
alter table papers add column if not exists link_override_by uuid references readers (user_id) on delete set null;
alter table papers drop constraint if exists papers_link_override_http;
alter table papers add constraint papers_link_override_http check (
  link_override is null or (link_override ~* '^https?://' and char_length(link_override) <= 2000));

-- Readers cannot update papers they did not add, so the one column is set through this function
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
         link_override_by = case when cleaned is null then null else auth.uid() end
   where id = p_paper_id;
  if not found then
    raise exception 'No such paper';
  end if;
end $$;
revoke all on function set_paper_link(text, text) from public, anon;
grant execute on function set_paper_link(text, text) to authenticated;
