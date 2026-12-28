-- The chapter was refocused in December 2026 and now has eight sections, all drafted by the AI
-- and all open to readers' edits (section 1 used to be written last, by hand). Safe to re-run.
drop policy if exists section_versions_insert on section_versions;
create policy section_versions_insert on section_versions for insert to authenticated
  with check (created_by = auth.uid() and section between 1 and 8 and current_stage() = 'section_review');
