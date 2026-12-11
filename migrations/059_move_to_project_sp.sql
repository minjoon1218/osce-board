-- 오스키실 예약판 · 업데이트 059 (구조)
-- 옛 두근두근 DB(khstilpjsvabimttzjww)의 예약판 표·함수·정책·권한을 2026-12-11 라이브 구조 그대로 떠서 초진 DB(project_SP, qanzbnrbiklcbaiaaneo)에 만듦
-- 자료는 이 파일에 없음. 옛 DB 표는 지우지 않음
set check_function_bodies = off;
set local search_path = public, extensions;
create extension if not exists btree_gist with schema extensions;
create sequence public.meal_windows_id_seq;
create sequence public.day_tiers_id_seq;
create table public.leaders (
  "team" text not null,
  "code" text not null,
  "name" text default ''::text,
  "unit" text,
  "exam_day" integer
);
create table public.admins (
  "code" text not null,
  "name" text default '관리자'::text
);
create table public.rooms (
  "room" integer not null,
  "thomas" boolean default true not null,
  "open" boolean default true not null,
  "memo" text default ''::text not null,
  "updated_at" timestamp with time zone default now()
);
create table public.units (
  "unit" text not null,
  "people" integer,
  "max_rooms" integer default 1 not null,
  "daily_min" integer default 120 not null
);
create table public.kits (
  "id" text not null,
  "status" text default 'in'::text not null,
  "who" text default ''::text,
  "at" timestamp with time zone default now()
);
create table public.settings (
  "key" text not null,
  "value" text default ''::text not null,
  "updated_at" timestamp with time zone default now()
);
create table public.rule_cfg (
  "key" text not null,
  "val" integer not null
);
create table public.day_tiers (
  "id" integer default nextval('public.day_tiers_id_seq'::regclass) not null,
  "from_day" integer not null,
  "to_day" integer not null,
  "label" text not null,
  "team_min" integer not null,
  "closed" boolean default false not null
);
create table public.meal_windows (
  "id" integer default nextval('public.meal_windows_id_seq'::regclass) not null,
  "start_min" integer not null,
  "end_min" integer not null,
  "factor" numeric default 0.5 not null
);
create table public.open_dates (
  "date" date not null,
  "opens_at" timestamp with time zone not null,
  "memo" text default ''::text not null
);
create table public.open_offsets (
  "exam_day" integer not null,
  "offset_min" integer not null
);
create table public.blocks (
  "id" uuid default gen_random_uuid() not null,
  "date" date not null,
  "start_min" integer not null,
  "end_min" integer not null,
  "reason" text default ''::text not null,
  "created_at" timestamp with time zone default now() not null,
  "rooms" integer[] default '{1,2,3,4,5,6}'::integer[] not null
);
create table public.bookings (
  "id" uuid default gen_random_uuid() not null,
  "date" date not null,
  "room" integer not null,
  "start_min" integer not null,
  "end_min" integer not null,
  "day_label" text default ''::text,
  "team" text not null,
  "content" text default ''::text,
  "kits" text[] default '{}'::text[] not null,
  "created_at" timestamp with time zone default now() not null,
  "fixed_id" uuid,
  "walkin" boolean default false not null,
  "bonus" boolean default false not null,
  "kit_times" jsonb default '[]'::jsonb not null
);
create table public.fixed_slots (
  "id" uuid default gen_random_uuid() not null,
  "team" text not null,
  "room" integer not null,
  "weekdays" integer[] not null,
  "start_min" integer not null,
  "end_min" integer not null,
  "date_from" date not null,
  "date_to" date not null,
  "kit_types" text[] default '{}'::text[] not null,
  "content" text default ''::text not null,
  "created_at" timestamp with time zone default now() not null
);
create table public.prac_codes (
  "unit" text not null,
  "code" text not null
);
create table public.prac_members (
  "id" uuid default gen_random_uuid() not null,
  "unit" text not null,
  "name" text not null,
  "active" boolean default true not null,
  "sort" integer default 0 not null,
  "created_at" timestamp with time zone default now() not null
);
create table public.prac_problems (
  "id" uuid default gen_random_uuid() not null,
  "unit" text not null,
  "type" text not null,
  "no" integer not null,
  "name" text default ''::text not null,
  "active" boolean default true not null,
  "related" text default ''::text not null
);
create table public.prac_days (
  "id" uuid default gen_random_uuid() not null,
  "unit" text not null,
  "date" date not null,
  "slots" integer default 2 not null,
  "problem_set" uuid[] default '{}'::uuid[] not null,
  "skipped" integer[] default '{}'::integer[] not null,
  "updated_at" timestamp with time zone default now() not null,
  "cfg" jsonb default '{}'::jsonb not null
);
create table public.prac_logs (
  "id" uuid default gen_random_uuid() not null,
  "unit" text not null,
  "date" date not null,
  "member_id" uuid not null,
  "problem_id" uuid not null,
  "feedback" text default ''::text not null,
  "observers" uuid[] default '{}'::uuid[] not null,
  "created_at" timestamp with time zone default now() not null
);
create table public.prac_assign (
  "id" uuid default gen_random_uuid() not null,
  "day_id" uuid not null,
  "slot" integer not null,
  "grp" integer not null,
  "ord" integer default 1 not null,
  "member_id" uuid not null,
  "problem_id" uuid not null,
  "feedback" text default ''::text not null,
  "updated_at" timestamp with time zone default now() not null
);
create table public.prac_fb (
  "id" uuid default gen_random_uuid() not null,
  "unit" text not null,
  "day_id" uuid,
  "slot" integer,
  "log_id" uuid,
  "member_id" uuid not null,
  "problem_id" uuid not null,
  "author_id" uuid,
  "text" text not null,
  "created_at" timestamp with time zone default now() not null,
  "updated_at" timestamp with time zone default now() not null
);
create table public.rpc_hits (
  "ip" text not null,
  "path" text not null,
  "ok" boolean,
  "at" timestamp with time zone default now() not null
);
alter sequence public.meal_windows_id_seq owned by public.meal_windows.id;
alter sequence public.day_tiers_id_seq owned by public.day_tiers.id;
alter table public.leaders add constraint "leaders_code_key" UNIQUE (code);
alter table public.leaders add constraint "leaders_pkey" PRIMARY KEY (team);
alter table public.admins add constraint "admins_pkey" PRIMARY KEY (code);
alter table public.rooms add constraint "rooms_pkey" PRIMARY KEY (room);
alter table public.rooms add constraint "rooms_room_check" CHECK (((room >= 1) AND (room <= 6)));
alter table public.units add constraint "units_pkey" PRIMARY KEY (unit);
alter table public.units add constraint "units_daily_min_check" CHECK (((daily_min >= 0) AND (daily_min <= 5760)));
alter table public.units add constraint "units_max_rooms_check" CHECK (((max_rooms >= 1) AND (max_rooms <= 6)));
alter table public.kits add constraint "kits_pkey" PRIMARY KEY (id);
alter table public.kits add constraint "kits_status_check" CHECK ((status = ANY (ARRAY['in'::text, 'out'::text])));
alter table public.settings add constraint "settings_pkey" PRIMARY KEY (key);
alter table public.rule_cfg add constraint "rule_cfg_pkey" PRIMARY KEY (key);
alter table public.day_tiers add constraint "day_tiers_pkey" PRIMARY KEY (id);
alter table public.day_tiers add constraint "day_tiers_team_min_check" CHECK (((team_min >= 0) AND (team_min <= 960)));
alter table public.meal_windows add constraint "meal_windows_pkey" PRIMARY KEY (id);
alter table public.meal_windows add constraint "meal_windows_check" CHECK ((((end_min >= 420) AND (end_min <= 1380)) AND (end_min > start_min)));
alter table public.meal_windows add constraint "meal_windows_factor_check" CHECK (((factor >= (0)::numeric) AND (factor <= (1)::numeric)));
alter table public.meal_windows add constraint "meal_windows_start_min_check" CHECK (((start_min >= 420) AND (start_min <= 1380)));
alter table public.open_dates add constraint "open_dates_pkey" PRIMARY KEY (date);
alter table public.open_offsets add constraint "open_offsets_pkey" PRIMARY KEY (exam_day);
alter table public.open_offsets add constraint "open_offsets_offset_min_check" CHECK (((offset_min >= '-1260'::integer) AND (offset_min <= 180)));
alter table public.blocks add constraint "blocks_pkey" PRIMARY KEY (id);
alter table public.blocks add constraint "blocks_check" CHECK (((end_min <= 1380) AND (end_min > start_min)));
alter table public.blocks add constraint "blocks_start_min_check" CHECK ((start_min >= 420));
alter table public.bookings add constraint "no_overlap" EXCLUDE USING gist (room WITH =, date WITH =, int4range(start_min, end_min) WITH &&);
alter table public.bookings add constraint "bookings_pkey" PRIMARY KEY (id);
alter table public.bookings add constraint "bookings_room_check" CHECK (((room >= 1) AND (room <= 6)));
alter table public.bookings add constraint "bookings_start_min_check" CHECK ((start_min >= 420));
alter table public.bookings add constraint "bookings_time_check" CHECK (((end_min <= 1380) AND (end_min > start_min)));
alter table public.fixed_slots add constraint "fixed_slots_pkey" PRIMARY KEY (id);
alter table public.fixed_slots add constraint "fixed_slots_check" CHECK (((end_min <= 1380) AND (end_min > start_min)));
alter table public.fixed_slots add constraint "fixed_slots_check1" CHECK ((date_to >= date_from));
alter table public.fixed_slots add constraint "fixed_slots_room_check" CHECK (((room >= 1) AND (room <= 6)));
alter table public.fixed_slots add constraint "fixed_slots_start_min_check" CHECK ((start_min >= 420));
alter table public.prac_codes add constraint "prac_codes_code_key" UNIQUE (code);
alter table public.prac_codes add constraint "prac_codes_pkey" PRIMARY KEY (unit);
alter table public.prac_members add constraint "prac_members_pkey" PRIMARY KEY (id);
alter table public.prac_members add constraint "prac_members_name_check" CHECK (((length(TRIM(BOTH FROM name)) >= 1) AND (length(TRIM(BOTH FROM name)) <= 20)));
alter table public.prac_problems add constraint "prac_problems_unit_type_no_key" UNIQUE (unit, type, no);
alter table public.prac_problems add constraint "prac_problems_pkey" PRIMARY KEY (id);
alter table public.prac_problems add constraint "prac_problems_no_check" CHECK (((no >= 1) AND (no <= 99)));
alter table public.prac_problems add constraint "prac_problems_type_check" CHECK ((type ~ '^[A-Z]$'::text));
alter table public.prac_days add constraint "prac_days_unit_date_key" UNIQUE (unit, date);
alter table public.prac_days add constraint "prac_days_pkey" PRIMARY KEY (id);
alter table public.prac_days add constraint "prac_days_slots_check" CHECK (((slots >= 1) AND (slots <= 6)));
alter table public.prac_logs add constraint "prac_logs_pkey" PRIMARY KEY (id);
alter table public.prac_logs add constraint "prac_logs_feedback_check" CHECK ((length(feedback) <= 2000));
alter table public.prac_assign add constraint "prac_assign_pkey" PRIMARY KEY (id);
alter table public.prac_assign add constraint "prac_assign_feedback_check" CHECK ((length(feedback) <= 2000));
alter table public.prac_assign add constraint "prac_assign_grp_check" CHECK (((grp >= 1) AND (grp <= 10)));
alter table public.prac_assign add constraint "prac_assign_slot_check" CHECK (((slot >= 1) AND (slot <= 6)));
alter table public.prac_fb add constraint "prac_fb_pkey" PRIMARY KEY (id);
alter table public.prac_fb add constraint "prac_fb_check" CHECK ((((day_id IS NOT NULL) AND (slot IS NOT NULL)) OR (log_id IS NOT NULL)));
alter table public.prac_fb add constraint "prac_fb_text_check" CHECK (((length(text) >= 1) AND (length(text) <= 2000)));
alter table public.bookings add constraint "bookings_team_fkey" FOREIGN KEY (team) REFERENCES public.leaders(team) ON UPDATE CASCADE;
alter table public.fixed_slots add constraint "fixed_slots_team_fkey" FOREIGN KEY (team) REFERENCES public.leaders(team) ON UPDATE CASCADE;
alter table public.prac_logs add constraint "prac_logs_member_id_fkey" FOREIGN KEY (member_id) REFERENCES public.prac_members(id);
alter table public.prac_logs add constraint "prac_logs_problem_id_fkey" FOREIGN KEY (problem_id) REFERENCES public.prac_problems(id);
alter table public.prac_assign add constraint "prac_assign_day_id_fkey" FOREIGN KEY (day_id) REFERENCES public.prac_days(id) ON DELETE CASCADE;
alter table public.prac_assign add constraint "prac_assign_member_id_fkey" FOREIGN KEY (member_id) REFERENCES public.prac_members(id);
alter table public.prac_assign add constraint "prac_assign_problem_id_fkey" FOREIGN KEY (problem_id) REFERENCES public.prac_problems(id);
alter table public.prac_fb add constraint "prac_fb_author_id_fkey" FOREIGN KEY (author_id) REFERENCES public.prac_members(id) ON DELETE SET NULL;
alter table public.prac_fb add constraint "prac_fb_day_id_fkey" FOREIGN KEY (day_id) REFERENCES public.prac_days(id) ON DELETE CASCADE;
alter table public.prac_fb add constraint "prac_fb_log_id_fkey" FOREIGN KEY (log_id) REFERENCES public.prac_logs(id) ON DELETE CASCADE;
alter table public.prac_fb add constraint "prac_fb_member_id_fkey" FOREIGN KEY (member_id) REFERENCES public.prac_members(id) ON DELETE CASCADE;
alter table public.prac_fb add constraint "prac_fb_problem_id_fkey" FOREIGN KEY (problem_id) REFERENCES public.prac_problems(id) ON DELETE CASCADE;
CREATE INDEX blocks_date_idx ON public.blocks USING btree (date);
CREATE INDEX rpc_hits_ip_at ON public.rpc_hits USING btree (ip, at DESC);
CREATE INDEX prac_fb_unit ON public.prac_fb USING btree (unit);
CREATE INDEX bookings_date_idx ON public.bookings USING btree (date);
CREATE INDEX prac_members_unit ON public.prac_members USING btree (unit);
CREATE INDEX prac_assign_day ON public.prac_assign USING btree (day_id);
CREATE INDEX prac_logs_unit ON public.prac_logs USING btree (unit);
alter table public.leaders enable row level security;
alter table public.admins enable row level security;
alter table public.rooms enable row level security;
alter table public.units enable row level security;
alter table public.kits enable row level security;
alter table public.settings enable row level security;
alter table public.rule_cfg enable row level security;
alter table public.day_tiers enable row level security;
alter table public.meal_windows enable row level security;
alter table public.open_dates enable row level security;
alter table public.open_offsets enable row level security;
alter table public.blocks enable row level security;
alter table public.bookings enable row level security;
alter table public.fixed_slots enable row level security;
alter table public.prac_codes enable row level security;
alter table public.prac_members enable row level security;
alter table public.prac_problems enable row level security;
alter table public.prac_days enable row level security;
alter table public.prac_logs enable row level security;
alter table public.prac_assign enable row level security;
alter table public.prac_fb enable row level security;
alter table public.rpc_hits enable row level security;
create policy "read kits" on public.kits as permissive for select to public using (true);
create policy "read meal_windows" on public.meal_windows as permissive for select to public using (true);
create policy "read day_tiers" on public.day_tiers as permissive for select to public using (true);
create policy "read open_dates" on public.open_dates as permissive for select to public using (true);
create policy "read settings" on public.settings as permissive for select to public using (true);
create policy "read open_offsets" on public.open_offsets as permissive for select to public using (true);
create policy "read rule_cfg" on public.rule_cfg as permissive for select to public using (true);
create policy "read bookings" on public.bookings as permissive for select to public using (true);
create policy "read blocks" on public.blocks as permissive for select to public using (true);
create policy "read rooms" on public.rooms as permissive for select to public using (true);
create policy "read units" on public.units as permissive for select to public using (true);
create policy "read fixed_slots" on public.fixed_slots as permissive for select to public using (true);
revoke all on public.leaders from anon, authenticated;
grant all on public.leaders to service_role;
grant all on public.leaders to anon, authenticated;
revoke all on public.admins from anon, authenticated;
grant all on public.admins to service_role;
grant all on public.admins to anon, authenticated;
revoke all on public.rooms from anon, authenticated;
grant all on public.rooms to service_role;
grant all on public.rooms to anon, authenticated;
revoke all on public.units from anon, authenticated;
grant all on public.units to service_role;
grant all on public.units to anon, authenticated;
revoke all on public.kits from anon, authenticated;
grant all on public.kits to service_role;
grant all on public.kits to anon, authenticated;
revoke all on public.settings from anon, authenticated;
grant all on public.settings to service_role;
grant all on public.settings to anon, authenticated;
revoke all on public.rule_cfg from anon, authenticated;
grant all on public.rule_cfg to service_role;
grant all on public.rule_cfg to anon, authenticated;
revoke all on public.day_tiers from anon, authenticated;
grant all on public.day_tiers to service_role;
grant all on public.day_tiers to anon, authenticated;
revoke all on public.meal_windows from anon, authenticated;
grant all on public.meal_windows to service_role;
grant all on public.meal_windows to anon, authenticated;
revoke all on public.open_dates from anon, authenticated;
grant all on public.open_dates to service_role;
grant all on public.open_dates to anon, authenticated;
revoke all on public.open_offsets from anon, authenticated;
grant all on public.open_offsets to service_role;
grant all on public.open_offsets to anon, authenticated;
revoke all on public.blocks from anon, authenticated;
grant all on public.blocks to service_role;
grant all on public.blocks to anon, authenticated;
revoke all on public.bookings from anon, authenticated;
grant all on public.bookings to service_role;
grant all on public.bookings to anon, authenticated;
revoke all on public.fixed_slots from anon, authenticated;
grant all on public.fixed_slots to service_role;
grant all on public.fixed_slots to anon, authenticated;
revoke all on public.prac_codes from anon, authenticated;
grant all on public.prac_codes to service_role;
revoke all on public.prac_members from anon, authenticated;
grant all on public.prac_members to service_role;
revoke all on public.prac_problems from anon, authenticated;
grant all on public.prac_problems to service_role;
revoke all on public.prac_days from anon, authenticated;
grant all on public.prac_days to service_role;
revoke all on public.prac_logs from anon, authenticated;
grant all on public.prac_logs to service_role;
revoke all on public.prac_assign from anon, authenticated;
grant all on public.prac_assign to service_role;
revoke all on public.prac_fb from anon, authenticated;
grant all on public.prac_fb to service_role;
revoke all on public.rpc_hits from anon, authenticated;
grant all on public.rpc_hits to service_role;
grant usage, select on sequence public.meal_windows_id_seq to anon, authenticated, service_role;
grant usage, select on sequence public.day_tiers_id_seq to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public._client_ip()
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public'
AS $function$
declare h json; v text;
begin
  begin h := current_setting('request.headers', true)::json; exception when others then return null; end;
  if h is null then return null; end if;
  v := nullif(trim(split_part(coalesce(h->>'x-forwarded-for',''), ',', 1)), '');
  if v is null then v := nullif(h->>'cf-connecting-ip',''); end if;
  if v is null then v := nullif(h->>'x-real-ip',''); end if;
  return v;
end $function$;
revoke all on function public._client_ip() from public, anon, authenticated;
grant execute on function public._client_ip() to public, anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public._login_guard(p_fn text, p_ok boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_ip text; v_fail int;
begin
  v_ip := public._client_ip();
  if v_ip is null then return; end if;
  select count(*) into v_fail from public.rpc_hits
   where ip = v_ip and ok = false and at > now() - interval '15 minutes';
  if v_fail >= 8 then
    raise sqlstate 'PGRST' using message = '{"code":"429","message":"로그인 시도가 너무 많습니다. 15분 후 다시 시도해 주세요."}';
  end if;
  if current_setting('transaction_read_only', true) <> 'on' then
    insert into public.rpc_hits(ip, path, ok) values (v_ip, '/rpc/'||p_fn, p_ok);
  end if;
end $function$;
revoke all on function public._login_guard(p_fn text, p_ok boolean) from public, anon, authenticated;
grant execute on function public._login_guard(p_fn text, p_ok boolean) to service_role;
CREATE OR REPLACE FUNCTION public.adjust_booking(p_code text, p_id uuid, p_delta integer)
 RETURNS bookings
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_admin boolean; v_team text; b public.bookings; v_row public.bookings;
  v_now timestamp := now() at time zone 'Asia/Seoul';
  v_nowmin int := extract(hour from v_now)::int * 60 + extract(minute from v_now)::int;
  v_end int;
begin
  if p_delta not in (-60, -30, 30, 60) then raise exception 'BAD_DELTA'; end if;
  v_admin := exists (select 1 from public.admins where code = upper(trim(p_code)));
  if not v_admin then
    select team into v_team from public.leaders where code = upper(trim(p_code));
    if v_team is null then raise exception 'NOT_LEADER'; end if;
  end if;

  select * into b from public.bookings where id = p_id for update;
  if not found then raise exception 'NOT_FOUND'; end if;
  if not v_admin then
    if b.team <> v_team then raise exception 'NOT_YOURS'; end if;
    if b.date <> v_now::date or v_nowmin < b.start_min or v_nowmin >= b.end_min then
      raise exception 'NOT_IN_USE';
    end if;
  end if;

  v_end := b.end_min + p_delta;
  if p_delta < 0 then
    if v_end <= b.start_min or (not v_admin and v_end <= v_nowmin) then raise exception 'TOO_SHORT'; end if;
  else
    if v_end > 1380 then raise exception 'CLOSE_TIME'; end if;
    if not v_admin and v_end - b.start_min > 180 then raise exception 'TOO_LONG'; end if;
    if public.kit_conflict(b.date, b.kits, b.kit_times, b.start_min, v_end, b.id) then raise exception 'KIT_TAKEN'; end if;
    if not v_admin then
      if exists (select 1 from public.blocks k
                 where k.date = b.date and b.room = any(k.rooms)
                   and int4range(k.start_min, k.end_min) && int4range(b.end_min, v_end)) then
        raise exception 'BLOCKED';
      end if;
      if exists (select 1 from public.rooms where room = b.room and not open) then raise exception 'ROOM_CLOSED'; end if;
      perform public.check_unit_limits(b.team, b.date, b.room, b.start_min, v_end, b.id,
                                       b.walkin or public.is_walkin(b.date, b.end_min));
    end if;
  end if;

  update public.bookings set end_min = v_end, kit_times = public.kit_times_norm(b.kits, b.kit_times, b.start_min, v_end)
   where id = b.id returning * into v_row;
  return v_row;
end $function$;
revoke all on function public.adjust_booking(p_code text, p_id uuid, p_delta integer) from public, anon, authenticated;
grant execute on function public.adjust_booking(p_code text, p_id uuid, p_delta integer) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_add_block(p_code text, p_date date, p_start integer, p_end integer, p_reason text, p_cancel boolean DEFAULT false, p_rooms integer[] DEFAULT '{1,2,3,4,5,6}'::integer[])
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare n int := 0; v_rooms int[];
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  if p_start < 420 or p_end > 1380 or p_end <= p_start then raise exception 'BAD_RANGE'; end if;
  select array_agg(distinct r order by r) into v_rooms from unnest(coalesce(p_rooms,'{}')) r where r between 1 and 6;
  if v_rooms is null then raise exception 'NO_ROOMS'; end if;
  insert into public.blocks (date, start_min, end_min, reason, rooms) values (p_date, p_start, p_end, coalesce(p_reason,''), v_rooms);
  if p_cancel then
    delete from public.bookings b
     where b.date = p_date and b.room = any(v_rooms) and int4range(b.start_min,b.end_min) && int4range(p_start,p_end);
    get diagnostics n = row_count;
  end if;
  return n;
end $function$;
revoke all on function public.admin_add_block(p_code text, p_date date, p_start integer, p_end integer, p_reason text, p_cancel boolean, p_rooms integer[]) from public, anon, authenticated;
grant execute on function public.admin_add_block(p_code text, p_date date, p_start integer, p_end integer, p_reason text, p_cancel boolean, p_rooms integer[]) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_add_fixed(p_code text, p_team text, p_room integer, p_weekdays integer[], p_start integer, p_end integer, p_from date, p_to date, p_kit_types text[], p_content text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_id uuid; v_team text := upper(trim(p_team)); d date; v_kits text[];
  n_ok int := 0; skipped json[] := '{}'; v_who text; missing text[];
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  if not exists (select 1 from public.leaders where team = v_team) then raise exception 'BAD_TEAM'; end if;
  if p_start < 420 or p_end > 1380 or p_end <= p_start then raise exception 'BAD_RANGE'; end if;
  if p_to < p_from or p_to - p_from > 180 then raise exception 'BAD_PERIOD'; end if;
  if coalesce(array_length(p_weekdays,1),0) = 0 then raise exception 'NO_DAYS'; end if;

  insert into public.fixed_slots (team, room, weekdays, start_min, end_min, date_from, date_to, kit_types, content)
  values (v_team, p_room, p_weekdays, p_start, p_end, p_from, p_to, coalesce(p_kit_types,'{}'), coalesce(p_content,''))
  returning id into v_id;

  d := greatest(p_from, (now() at time zone 'Asia/Seoul')::date);
  while d <= p_to loop
    if extract(dow from d)::int = any(p_weekdays) then
      v_who := null;
      select team into v_who from public.bookings b
       where b.date = d and b.room = p_room and int4range(b.start_min,b.end_min) && int4range(p_start,p_end) limit 1;
      if v_who is not null then
        skipped := skipped || json_build_object('date', d, 'reason', v_who||'조 신청과 겹침');
      elsif exists (select 1 from public.bookings b where b.date = d and b.team = v_team
                    and int4range(b.start_min,b.end_min) && int4range(p_start,p_end)) then
        skipped := skipped || json_build_object('date', d, 'reason', '같은 조가 다른 방 사용 중');
      else
        v_kits := public.pick_kits(d, p_start, p_end, p_kit_types, null);
        missing := null;
        select array_agg(t) into missing from unnest(coalesce(p_kit_types,'{}')) t
         where not exists (select 1 from unnest(v_kits) k where split_part(k,'-',1) = t);
        insert into public.bookings (date, room, start_min, end_min, day_label, team, content, kits, fixed_id)
        values (d, p_room, p_start, p_end, '', v_team, coalesce(p_content,''), v_kits, v_id);
        n_ok := n_ok + 1;
        if missing is not null then
          skipped := skipped || json_build_object('date', d, 'reason', '재료 부족: '||array_to_string(missing, ','), 'created', true);
        end if;
      end if;
    end if;
    d := d + 1;
  end loop;
  return json_build_object('id', v_id, 'created', n_ok, 'notes', to_json(skipped));
end $function$;
revoke all on function public.admin_add_fixed(p_code text, p_team text, p_room integer, p_weekdays integer[], p_start integer, p_end integer, p_from date, p_to date, p_kit_types text[], p_content text) from public, anon, authenticated;
grant execute on function public.admin_add_fixed(p_code text, p_team text, p_room integer, p_weekdays integer[], p_start integer, p_end integer, p_from date, p_to date, p_kit_types text[], p_content text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_delete_block(p_code text, p_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  delete from public.blocks where id = p_id;
  return found;
end $function$;
revoke all on function public.admin_delete_block(p_code text, p_id uuid) from public, anon, authenticated;
grant execute on function public.admin_delete_block(p_code text, p_id uuid) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_delete_fixed(p_code text, p_id uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare n int;
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  delete from public.bookings where fixed_id = p_id and date >= (now() at time zone 'Asia/Seoul')::date;
  get diagnostics n = row_count;
  delete from public.fixed_slots where id = p_id;
  return n;
end $function$;
revoke all on function public.admin_delete_fixed(p_code text, p_id uuid) from public, anon, authenticated;
grant execute on function public.admin_delete_fixed(p_code text, p_id uuid) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_cfg(p_code text, p_key text, p_val integer)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  if p_key not in ('walkin_min', 'prac_min_day', 'prac_max_day') or p_val < 0 or p_val > 960 then raise exception 'BAD_CFG'; end if;
  insert into public.rule_cfg values (p_key, p_val) on conflict (key) do update set val = excluded.val;
  return true;
end $function$;
revoke all on function public.admin_set_cfg(p_code text, p_key text, p_val integer) from public, anon, authenticated;
grant execute on function public.admin_set_cfg(p_code text, p_key text, p_val integer) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_fixed_period(p_code text, p_id uuid, p_from date, p_to date)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  f public.fixed_slots; d date; v_today date := (now() at time zone 'Asia/Seoul')::date;
  n_add int := 0; n_del int := 0; notes json[] := '{}'; v_who text; v_kits text[]; missing text[];
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  select * into f from public.fixed_slots where id = p_id for update;
  if not found then raise exception 'NOT_FOUND'; end if;
  if p_to < p_from or p_to - p_from > 180 then raise exception 'BAD_PERIOD'; end if;

  delete from public.bookings
   where fixed_id = p_id and date >= v_today and (date < p_from or date > p_to);
  get diagnostics n_del = row_count;

  update public.fixed_slots set date_from = p_from, date_to = p_to where id = p_id;

  d := greatest(p_from, v_today);
  while d <= p_to loop
    if extract(dow from d)::int = any(f.weekdays)
       and not exists (select 1 from public.bookings where fixed_id = p_id and date = d) then
      v_who := null;
      select team into v_who from public.bookings b
       where b.date = d and b.room = f.room and int4range(b.start_min,b.end_min) && int4range(f.start_min,f.end_min) limit 1;
      if v_who is not null then
        notes := notes || json_build_object('date', d, 'reason', v_who||'조 신청과 겹침');
      elsif exists (select 1 from public.bookings b where b.date = d and b.team = f.team
                    and int4range(b.start_min,b.end_min) && int4range(f.start_min,f.end_min)) then
        notes := notes || json_build_object('date', d, 'reason', '같은 조가 다른 방 사용 중');
      else
        v_kits := public.pick_kits(d, f.start_min, f.end_min, f.kit_types, null);
        missing := null;
        select array_agg(t) into missing from unnest(f.kit_types) t
         where not exists (select 1 from unnest(v_kits) k where split_part(k,'-',1) = t);
        insert into public.bookings (date, room, start_min, end_min, day_label, team, content, kits, fixed_id)
        values (d, f.room, f.start_min, f.end_min, '', f.team, f.content, v_kits, p_id);
        n_add := n_add + 1;
        if missing is not null then
          notes := notes || json_build_object('date', d, 'reason', '재료 부족: '||array_to_string(missing, ','), 'created', true);
        end if;
      end if;
    end if;
    d := d + 1;
  end loop;
  return json_build_object('added', n_add, 'removed', n_del, 'notes', to_json(notes));
end $function$;
revoke all on function public.admin_set_fixed_period(p_code text, p_id uuid, p_from date, p_to date) from public, anon, authenticated;
grant execute on function public.admin_set_fixed_period(p_code text, p_id uuid, p_from date, p_to date) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_kits(p_code text, p_id uuid, p_kit_types text[], p_series boolean DEFAULT false)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare b public.bookings; r record; v_kits text[]; keep text[]; t text; n int := 0; short json[] := '{}';
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  select * into b from public.bookings where id = p_id;
  if not found then raise exception 'NOT_FOUND'; end if;
  if p_series and b.fixed_id is not null then
    update public.fixed_slots set kit_types = coalesce(p_kit_types,'{}') where id = b.fixed_id;
  end if;
  for r in select * from public.bookings
            where (p_series and b.fixed_id is not null and fixed_id = b.fixed_id and date >= (now() at time zone 'Asia/Seoul')::date)
               or id = p_id
            order by date
  loop
    select coalesce(array_agg(k),'{}') into keep from unnest(r.kits) k where split_part(k,'-',1) = any(coalesce(p_kit_types,'{}'));
    v_kits := keep;
    foreach t in array coalesce(p_kit_types,'{}') loop
      if not exists (select 1 from unnest(keep) k where split_part(k,'-',1) = t) then
        v_kits := v_kits || public.pick_kits(r.date, r.start_min, r.end_min, array[t], r.id);
        if not exists (select 1 from unnest(v_kits) k where split_part(k,'-',1) = t) then
          short := short || json_build_object('date', r.date, 'kit', t);
        end if;
      end if;
    end loop;
    update public.bookings set kits = v_kits, kit_times = public.kit_times_norm(v_kits, r.kit_times, r.start_min, r.end_min) where id = r.id;
    n := n + 1;
  end loop;
  return json_build_object('updated', n, 'short', to_json(short));
end $function$;
revoke all on function public.admin_set_kits(p_code text, p_id uuid, p_kit_types text[], p_series boolean) from public, anon, authenticated;
grant execute on function public.admin_set_kits(p_code text, p_id uuid, p_kit_types text[], p_series boolean) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_meal(p_code text, p_starts integer[], p_ends integer[], p_factor numeric)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare i int;
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  if coalesce(array_length(p_starts,1),0) <> coalesce(array_length(p_ends,1),0) then raise exception 'BAD_RANGE'; end if;
  delete from public.meal_windows where true;
  for i in 1..coalesce(array_length(p_starts,1),0) loop
    insert into public.meal_windows (start_min, end_min, factor) values (p_starts[i], p_ends[i], p_factor);
  end loop;
  return true;
end $function$;
revoke all on function public.admin_set_meal(p_code text, p_starts integer[], p_ends integer[], p_factor numeric) from public, anon, authenticated;
grant execute on function public.admin_set_meal(p_code text, p_starts integer[], p_ends integer[], p_factor numeric) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_notice(p_code text, p_text text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  insert into public.settings (key, value, updated_at) values ('notice', coalesce(p_text,''), now())
  on conflict (key) do update set value = excluded.value, updated_at = now();
  return true;
end $function$;
revoke all on function public.admin_set_notice(p_code text, p_text text) from public, anon, authenticated;
grant execute on function public.admin_set_notice(p_code text, p_text text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_offset(p_code text, p_exam_day integer, p_offset integer)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  insert into public.open_offsets values (p_exam_day, p_offset)
  on conflict (exam_day) do update set offset_min = excluded.offset_min;
  return true;
end $function$;
revoke all on function public.admin_set_offset(p_code text, p_exam_day integer, p_offset integer) from public, anon, authenticated;
grant execute on function public.admin_set_offset(p_code text, p_exam_day integer, p_offset integer) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_room(p_code text, p_room integer, p_thomas boolean, p_open boolean, p_memo text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  update public.rooms set thomas = p_thomas, open = p_open, memo = coalesce(p_memo,''), updated_at = now()
   where room = p_room;
  return found;
end $function$;
revoke all on function public.admin_set_room(p_code text, p_room integer, p_thomas boolean, p_open boolean, p_memo text) from public, anon, authenticated;
grant execute on function public.admin_set_room(p_code text, p_room integer, p_thomas boolean, p_open boolean, p_memo text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_team_rule(p_code text, p_team text, p_unit text, p_exam_day integer)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := upper(trim(coalesce(nullif(p_unit,''), p_team)));
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  update public.leaders set unit = u, exam_day = p_exam_day where team = upper(trim(p_team));
  insert into public.units (unit) values (u) on conflict do nothing;
  return found;
end $function$;
revoke all on function public.admin_set_team_rule(p_code text, p_team text, p_unit text, p_exam_day integer) from public, anon, authenticated;
grant execute on function public.admin_set_team_rule(p_code text, p_team text, p_unit text, p_exam_day integer) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_tier(p_code text, p_id integer, p_team_min integer)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  if p_team_min < 0 or p_team_min > 960 then raise exception 'BAD_CFG'; end if;
  update public.day_tiers set team_min = p_team_min where id = p_id;
  return found;
end $function$;
revoke all on function public.admin_set_tier(p_code text, p_id integer, p_team_min integer) from public, anon, authenticated;
grant execute on function public.admin_set_tier(p_code text, p_id integer, p_team_min integer) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_tier_closed(p_code text, p_id integer, p_closed boolean)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  update public.day_tiers set closed = p_closed where id = p_id;
  return found;
end $function$;
revoke all on function public.admin_set_tier_closed(p_code text, p_id integer, p_closed boolean) from public, anon, authenticated;
grant execute on function public.admin_set_tier_closed(p_code text, p_id integer, p_closed boolean) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.admin_set_unit(p_code text, p_unit text, p_people integer, p_max_rooms integer, p_daily_min integer)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not exists (select 1 from public.admins where code = upper(trim(p_code))) then raise exception 'NOT_ADMIN'; end if;
  insert into public.units (unit, people, max_rooms, daily_min) values (upper(trim(p_unit)), p_people, p_max_rooms, p_daily_min)
  on conflict (unit) do update set people = excluded.people, max_rooms = excluded.max_rooms, daily_min = excluded.daily_min;
  return true;
end $function$;
revoke all on function public.admin_set_unit(p_code text, p_unit text, p_people integer, p_max_rooms integer, p_daily_min integer) from public, anon, authenticated;
grant execute on function public.admin_set_unit(p_code text, p_unit text, p_people integer, p_max_rooms integer, p_daily_min integer) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.auth_code(p_code text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v json;
begin
  select case
    when exists (select 1 from public.admins where code = upper(trim(p_code)))
      then json_build_object('role','admin','team',null)
    when exists (select 1 from public.leaders where code = upper(trim(p_code)))
      then json_build_object('role','leader','team',(select team from public.leaders where code = upper(trim(p_code))))
    else null end into v;
  perform public._login_guard('auth_code', v is not null);
  return v;
end $function$;
revoke all on function public.auth_code(p_code text) from public, anon, authenticated;
grant execute on function public.auth_code(p_code text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.cancel_booking(p_code text, p_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_team text; v_admin boolean; n int;
begin
  v_admin := exists (select 1 from public.admins where code = upper(trim(p_code)));
  if v_admin then
    delete from public.bookings where id = p_id;
  else
    select team into v_team from public.leaders where code = upper(trim(p_code));
    if v_team is null then raise exception 'NOT_LEADER'; end if;
    delete from public.bookings where id = p_id and team = v_team;
  end if;
  get diagnostics n = row_count;
  return n > 0;
end $function$;
revoke all on function public.cancel_booking(p_code text, p_id uuid) from public, anon, authenticated;
grant execute on function public.cancel_booking(p_code text, p_id uuid) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.charge_min(p_start integer, p_end integer)
 RETURNS numeric
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select (p_end - p_start) - coalesce(sum(greatest(0, least(p_end, w.end_min) - greatest(p_start, w.start_min)) * (1 - w.factor)), 0)
    from public.meal_windows w;
$function$;
revoke all on function public.charge_min(p_start integer, p_end integer) from public, anon, authenticated;
grant execute on function public.charge_min(p_start integer, p_end integer) to service_role;
CREATE OR REPLACE FUNCTION public.check_unit_limits(p_team text, p_date date, p_room integer, p_start integer, p_end integer, p_exclude uuid, p_walkin boolean)
 RETURNS void
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.unit_of(p_team); mr int; v_free boolean := p_walkin;
begin
  if public.team_closed(p_team) then raise exception 'TEAM_CLOSED'; end if;
  if not v_free and p_exclude is not null then
    v_free := exists (select 1 from public.bookings where id = p_exclude and (bonus or fixed_id is not null));
  end if;
  if not v_free and public.unit_used(u, p_date, p_exclude) + public.charge_min(p_start, p_end) > public.unit_cap(u, p_date) then
    raise exception 'DAILY_CAP';
  end if;
  mr := coalesce((select max_rooms from public.units where unit = u), 1);
  if (select count(*) from public.bookings b
       where b.date = p_date and b.id is distinct from p_exclude and public.unit_of(b.team) = u
         and int4range(b.start_min,b.end_min) && int4range(p_start,p_end)) >= mr then
    raise exception 'TEAM_BUSY';
  end if;
  if public.unit_run(u, p_date, p_room, p_start, p_end, p_exclude) > 180 then
    raise exception 'RUN_LIMIT';
  end if;
end $function$;
revoke all on function public.check_unit_limits(p_team text, p_date date, p_room integer, p_start integer, p_end integer, p_exclude uuid, p_walkin boolean) from public, anon, authenticated;
grant execute on function public.check_unit_limits(p_team text, p_date date, p_room integer, p_start integer, p_end integer, p_exclude uuid, p_walkin boolean) to service_role;
CREATE OR REPLACE FUNCTION public.create_booking(p_code text, p_date date, p_room integer, p_start integer, p_dur integer, p_day text, p_content text, p_kits text[], p_team text DEFAULT NULL::text, p_kit_times jsonb DEFAULT NULL::jsonb)
 RETURNS bookings
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_team text; v_admin boolean; v_row public.bookings; v_walk boolean := false;
  v_now timestamp := now() at time zone 'Asia/Seoul';
begin
  v_admin := exists (select 1 from public.admins where code = upper(trim(p_code)));
  if v_admin then
    v_team := upper(trim(p_team));
    if v_team is null or not exists (select 1 from public.leaders where team = v_team) then
      raise exception 'BAD_TEAM';
    end if;
  else
    select team into v_team from public.leaders where code = upper(trim(p_code));
    if v_team is null then raise exception 'NOT_LEADER'; end if;
    if p_date < v_now::date
       or (p_date = v_now::date and p_start + p_dur <= extract(hour from v_now)::int*60 + extract(minute from v_now)::int) then
      raise exception 'PAST';
    end if;
    if p_date > public.last_bookable_for(v_team) then raise exception 'TOO_FAR'; end if;
    v_walk := public.is_walkin(p_date, p_start);
  end if;

  if p_dur is null or p_dur < 30 or p_dur % 30 <> 0 then raise exception 'BAD_DURATION'; end if;
  if not v_admin and p_dur not in (60,120,180) then raise exception 'BAD_DURATION'; end if;
  if p_start < 420 or p_start + p_dur > 1380 then raise exception 'BAD_RANGE'; end if;
  if not v_admin and exists (select 1 from public.blocks k
             where k.date = p_date and p_room = any(k.rooms) and int4range(k.start_min,k.end_min) && int4range(p_start,p_start+p_dur)) then
    raise exception 'BLOCKED';
  end if;
  if exists (select 1 from public.rooms where room = p_room and not open) then raise exception 'ROOM_CLOSED'; end if;
  if not v_admin then
    perform public.check_unit_limits(v_team, p_date, p_room, p_start, p_start + p_dur, null, v_walk);
  end if;
  if not public.kit_times_ok(p_kits, p_kit_times, p_start, p_start + p_dur) then raise exception 'BAD_KIT_TIME'; end if;
  if public.kit_conflict(p_date, p_kits, p_kit_times, p_start, p_start + p_dur, null) then raise exception 'KIT_TAKEN'; end if;
  insert into public.bookings(date,room,start_min,end_min,day_label,team,content,kits,walkin,bonus,kit_times)
  values (p_date,p_room,p_start,p_start+p_dur,coalesce(p_day,''),v_team,coalesce(p_content,''),coalesce(p_kits,'{}'),v_walk,v_admin,public.kit_times_norm(p_kits, p_kit_times, p_start, p_start + p_dur))
  returning * into v_row;
  return v_row;
end $function$;
revoke all on function public.create_booking(p_code text, p_date date, p_room integer, p_start integer, p_dur integer, p_day text, p_content text, p_kits text[], p_team text, p_kit_times jsonb) from public, anon, authenticated;
grant execute on function public.create_booking(p_code text, p_date date, p_room integer, p_start integer, p_dur integer, p_day text, p_content text, p_kits text[], p_team text, p_kit_times jsonb) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.is_walkin(p_date date, p_start integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select p_date = (now() at time zone 'Asia/Seoul')::date
     and p_start <= extract(hour from now() at time zone 'Asia/Seoul')::int * 60
                  + extract(minute from now() at time zone 'Asia/Seoul')::int
                  + coalesce((select val from public.rule_cfg where key = 'walkin_min'), 120);
$function$;
revoke all on function public.is_walkin(p_date date, p_start integer) from public, anon, authenticated;
grant execute on function public.is_walkin(p_date date, p_start integer) to service_role;
CREATE OR REPLACE FUNCTION public.kit_conflict(p_date date, p_kits text[], p_times jsonb, p_s integer, p_e integer, p_exclude uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.kit_eff(p_kits, p_times, p_s, p_e) m
      join public.bookings o on o.date = p_date and o.id is distinct from p_exclude and m.k = any(o.kits)
      join lateral public.kit_eff(o.kits, o.kit_times, o.start_min, o.end_min) x on x.k = m.k
     where int4range(m.s, m.e) && int4range(x.s, x.e));
$function$;
revoke all on function public.kit_conflict(p_date date, p_kits text[], p_times jsonb, p_s integer, p_e integer, p_exclude uuid) from public, anon, authenticated;
grant execute on function public.kit_conflict(p_date date, p_kits text[], p_times jsonb, p_s integer, p_e integer, p_exclude uuid) to service_role;
CREATE OR REPLACE FUNCTION public.kit_eff(p_kits text[], p_times jsonb, p_s integer, p_e integer)
 RETURNS TABLE(k text, s integer, e integer)
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select kk, coalesce(t.s, p_s), coalesce(t.e, p_e)
    from unnest(coalesce(p_kits, '{}')) kk
    left join lateral (select (j->>'s')::int s, (j->>'e')::int e
                         from jsonb_array_elements(coalesce(p_times, '[]'::jsonb)) j where j->>'k' = kk) t on true;
$function$;
revoke all on function public.kit_eff(p_kits text[], p_times jsonb, p_s integer, p_e integer) from public, anon, authenticated;
grant execute on function public.kit_eff(p_kits text[], p_times jsonb, p_s integer, p_e integer) to public, anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.kit_times_norm(p_kits text[], p_times jsonb, p_s integer, p_e integer)
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object('k', k, 's', s2, 'e', e2) order by k, s2), '[]'::jsonb)
    from (select j->>'k' k, greatest((j->>'s')::int, p_s) s2, least((j->>'e')::int, p_e) e2
            from jsonb_array_elements(coalesce(p_times, '[]'::jsonb)) j
           where (j->>'k') = any(coalesce(p_kits, '{}'))) x
   where s2 < e2 and not (s2 = p_s and e2 = p_e);
$function$;
revoke all on function public.kit_times_norm(p_kits text[], p_times jsonb, p_s integer, p_e integer) from public, anon, authenticated;
grant execute on function public.kit_times_norm(p_kits text[], p_times jsonb, p_s integer, p_e integer) to public, anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.kit_times_ok(p_kits text[], p_times jsonb, p_s integer, p_e integer)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select not exists (
    select 1 from jsonb_array_elements(coalesce(p_times, '[]'::jsonb)) j
     where not ((j->>'k') = any(coalesce(p_kits, '{}')))
        or (j->>'s')::int is null or (j->>'e')::int is null
        or (j->>'s')::int < p_s or (j->>'e')::int > p_e or (j->>'s')::int >= (j->>'e')::int
        or (j->>'s')::int % 30 <> 0 or (j->>'e')::int % 30 <> 0);
$function$;
revoke all on function public.kit_times_ok(p_kits text[], p_times jsonb, p_s integer, p_e integer) from public, anon, authenticated;
grant execute on function public.kit_times_ok(p_kits text[], p_times jsonb, p_s integer, p_e integer) to public, anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.last_bookable()
 RETURNS date
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select greatest(
    (now() at time zone 'Asia/Seoul')::date
      + case when (now() at time zone 'Asia/Seoul')::time >= time '21:00' then 1 else 0 end,
    coalesce((select max(date) from public.open_dates where opens_at <= now()), date '1900-01-01'));
$function$;
revoke all on function public.last_bookable() from public, anon, authenticated;
grant execute on function public.last_bookable() to public, anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.last_bookable_for(p_team text)
 RETURNS date
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select greatest(
    (now() at time zone 'Asia/Seoul')::date
      + case when (now() at time zone 'Asia/Seoul')::time >= time '21:00' + make_interval(mins => public.open_offset_of(p_team)) then 1 else 0 end,
    coalesce((select max(date) from public.open_dates where opens_at <= now()), date '1900-01-01'));
$function$;
revoke all on function public.last_bookable_for(p_team text) from public, anon, authenticated;
grant execute on function public.last_bookable_for(p_team text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.leader_login(p_code text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v text;
begin
  select team into v from public.leaders where code = upper(trim(p_code));
  perform public._login_guard('leader_login', v is not null);
  return v;
end $function$;
revoke all on function public.leader_login(p_code text) from public, anon, authenticated;
grant execute on function public.leader_login(p_code text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.list_team_rules()
 RETURNS TABLE(team text, unit text, exam_day integer, open_offset integer)
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select l.team, coalesce(l.unit, l.team), l.exam_day, public.open_offset_of(l.team) from public.leaders l order by l.team;
$function$;
revoke all on function public.list_team_rules() from public, anon, authenticated;
grant execute on function public.list_team_rules() to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.list_teams()
 RETURNS SETOF text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select team from public.leaders order by team;
$function$;
revoke all on function public.list_teams() from public, anon, authenticated;
grant execute on function public.list_teams() to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.open_offset_of(p_team text)
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(
    (select o.offset_min from public.open_offsets o join public.leaders l on l.exam_day = o.exam_day where l.team = p_team),
    (select offset_min from public.open_offsets where exam_day = 0), 0);
$function$;
revoke all on function public.open_offset_of(p_team text) from public, anon, authenticated;
grant execute on function public.open_offset_of(p_team text) to service_role;
CREATE OR REPLACE FUNCTION public.osce_roll_day(p_date date DEFAULT ((now() AT TIME ZONE 'Asia/Seoul'::text))::date)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare f int := 3 + (p_date - date '2026-11-15'); l int := least(f + 5, 12); d int; v_open boolean;
begin
  for d in 3..12 loop
    v_open := d between f and l;
    if not exists (select 1 from public.day_tiers where from_day = d and to_day = d) then
      insert into public.day_tiers (id, from_day, to_day, label, team_min, closed)
      values ((select coalesce(max(id), 0) + 1 from public.day_tiers), d, d, d || '일차', 960, not v_open);
    else
      update public.day_tiers set closed = not v_open, team_min = case when v_open then 960 else team_min end where from_day = d and to_day = d;
    end if;
    if v_open then
      insert into public.open_offsets (exam_day, offset_min) values (d, 10 * (d - f + 1))
      on conflict (exam_day) do update set offset_min = excluded.offset_min;
    end if;
  end loop;
  if f > 12 then
    perform cron.unschedule(jobid) from cron.job where jobname = 'osce-roll-daily';
    return 'done';
  end if;
  return format('open %s..%s', f, l);
end $function$;
revoke all on function public.osce_roll_day(p_date date) from public, anon, authenticated;
grant execute on function public.osce_roll_day(p_date date) to service_role;
CREATE OR REPLACE FUNCTION public.pick_kits(p_date date, p_start integer, p_end integer, p_types text[], p_exclude uuid)
 RETURNS text[]
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare t text; s int; out text[] := '{}';
begin
  foreach t in array coalesce(p_types,'{}') loop
    for s in 1..2 loop
      if not public.kit_conflict(p_date, array[t||'-'||s], '[]'::jsonb, p_start, p_end, p_exclude) then
        out := out || (t||'-'||s); exit;
      end if;
    end loop;
  end loop;
  return out;
end $function$;
revoke all on function public.pick_kits(p_date date, p_start integer, p_end integer, p_types text[], p_exclude uuid) from public, anon, authenticated;
grant execute on function public.pick_kits(p_date date, p_start integer, p_end integer, p_types text[], p_exclude uuid) to service_role;
CREATE OR REPLACE FUNCTION public.prac_add_log(p_code text, p_unit text, p_date date, p_member uuid, p_problem uuid, p_feedback text, p_observers uuid[])
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit_ro(p_code, p_unit); v_id uuid;
begin
  if not exists (select 1 from public.prac_members where id = p_member and unit = u)
     or not exists (select 1 from public.prac_problems where id = p_problem and unit = u)
     or exists (select 1 from unnest(coalesce(p_observers, '{}')) o where not exists (select 1 from public.prac_members where id = o and unit = u)) then
    raise exception 'BAD_ITEM';
  end if;
  insert into public.prac_logs (unit, date, member_id, problem_id, feedback, observers)
  values (u, p_date, p_member, p_problem, '', array_remove(coalesce(p_observers, '{}'), p_member)) returning id into v_id;
  if length(trim(coalesce(p_feedback, ''))) > 0 then
    insert into public.prac_fb (unit, log_id, member_id, problem_id, text) values (u, v_id, p_member, p_problem, left(trim(p_feedback), 2000));
  end if;
  return public.prac_load(p_code, p_unit);
end $function$;
revoke all on function public.prac_add_log(p_code text, p_unit text, p_date date, p_member uuid, p_problem uuid, p_feedback text, p_observers uuid[]) from public, anon, authenticated;
grant execute on function public.prac_add_log(p_code text, p_unit text, p_date date, p_member uuid, p_problem uuid, p_feedback text, p_observers uuid[]) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_auth(p_code text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_unit text;
begin
  select unit into v_unit from public.prac_codes where code = upper(trim(p_code));
  if v_unit is not null then
    perform public._login_guard('prac_auth', true);
    return json_build_object('role', 'member', 'team', null, 'unit', v_unit);
  end if;
  return public.auth_code(p_code);
end $function$;
revoke all on function public.prac_auth(p_code text) from public, anon, authenticated;
grant execute on function public.prac_auth(p_code text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_day_ok(p_day integer)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select p_day is not null
     and p_day >= coalesce((select val from public.rule_cfg where key = 'prac_min_day'), 1)
     and p_day <= coalesce((select val from public.rule_cfg where key = 'prac_max_day'), 4);
$function$;
revoke all on function public.prac_day_ok(p_day integer) from public, anon, authenticated;
grant execute on function public.prac_day_ok(p_day integer) to service_role;
CREATE OR REPLACE FUNCTION public.prac_delete_day(p_code text, p_unit text, p_day uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit(p_code, p_unit);
begin
  delete from public.prac_days where id = p_day and unit = u;
  return found;
end $function$;
revoke all on function public.prac_delete_day(p_code text, p_unit text, p_day uuid) from public, anon, authenticated;
grant execute on function public.prac_delete_day(p_code text, p_unit text, p_day uuid) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_delete_log(p_code text, p_unit text, p_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit_ro(p_code, p_unit);
begin
  delete from public.prac_logs where id = p_id and unit = u;
  return found;
end $function$;
revoke all on function public.prac_delete_log(p_code text, p_unit text, p_id uuid) from public, anon, authenticated;
grant execute on function public.prac_delete_log(p_code text, p_unit text, p_id uuid) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_edit_log(p_code text, p_unit text, p_id uuid, p_feedback text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit_ro(p_code, p_unit); g record; t text := left(trim(coalesce(p_feedback, '')), 2000); v uuid;
begin
  select id, member_id, problem_id into g from public.prac_logs where id = p_id and unit = u;
  if not found then return false; end if;
  select id into v from public.prac_fb where log_id = g.id and author_id is null and created_at > now() - interval '30 minutes' order by created_at desc limit 1;
  if t = '' then
    if v is not null then delete from public.prac_fb where id = v; end if;
  elsif v is not null then
    update public.prac_fb set text = t, updated_at = now() where id = v;
  else
    insert into public.prac_fb (unit, log_id, member_id, problem_id, text) values (u, g.id, g.member_id, g.problem_id, t);
  end if;
  return true;
end $function$;
revoke all on function public.prac_edit_log(p_code text, p_unit text, p_id uuid, p_feedback text) from public, anon, authenticated;
grant execute on function public.prac_edit_log(p_code text, p_unit text, p_id uuid, p_feedback text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_fb_add(p_code text, p_unit text, p_day uuid, p_slot integer, p_log uuid, p_member uuid, p_problem uuid, p_author uuid, p_text text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit_ro(p_code, p_unit); v public.prac_fb;
begin
  if length(trim(coalesce(p_text, ''))) = 0 then raise exception 'EMPTY'; end if;
  if not exists (select 1 from public.prac_members where id = p_member and unit = u)
     or not exists (select 1 from public.prac_problems where id = p_problem and unit = u)
     or (p_author is not null and not exists (select 1 from public.prac_members where id = p_author and unit = u))
     or (p_day is not null and not exists (select 1 from public.prac_days where id = p_day and unit = u))
     or (p_log is not null and not exists (select 1 from public.prac_logs where id = p_log and unit = u))
     or (p_day is null and p_log is null) then
    raise exception 'BAD_ITEM';
  end if;
  insert into public.prac_fb (unit, day_id, slot, log_id, member_id, problem_id, author_id, text)
  values (u, p_day, case when p_day is null then null else p_slot end, p_log, p_member, p_problem, p_author, left(trim(p_text), 2000))
  returning * into v;
  return row_to_json(v);
end $function$;
revoke all on function public.prac_fb_add(p_code text, p_unit text, p_day uuid, p_slot integer, p_log uuid, p_member uuid, p_problem uuid, p_author uuid, p_text text) from public, anon, authenticated;
grant execute on function public.prac_fb_add(p_code text, p_unit text, p_day uuid, p_slot integer, p_log uuid, p_member uuid, p_problem uuid, p_author uuid, p_text text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_fb_del(p_code text, p_unit text, p_id uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit_ro(p_code, p_unit);
begin
  delete from public.prac_fb where id = p_id and unit = u;
  return found;
end $function$;
revoke all on function public.prac_fb_del(p_code text, p_unit text, p_id uuid) from public, anon, authenticated;
grant execute on function public.prac_fb_del(p_code text, p_unit text, p_id uuid) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_fb_edit(p_code text, p_unit text, p_id uuid, p_text text, p_author uuid DEFAULT NULL::uuid)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit_ro(p_code, p_unit);
begin
  if length(trim(coalesce(p_text, ''))) = 0 then raise exception 'EMPTY'; end if;
  if p_author is not null and not exists (select 1 from public.prac_members where id = p_author and unit = u) then raise exception 'BAD_ITEM'; end if;
  update public.prac_fb set text = left(trim(p_text), 2000), author_id = coalesce(p_author, author_id), updated_at = now() where id = p_id and unit = u;
  return found;
end $function$;
revoke all on function public.prac_fb_edit(p_code text, p_unit text, p_id uuid, p_text text, p_author uuid) from public, anon, authenticated;
grant execute on function public.prac_fb_edit(p_code text, p_unit text, p_id uuid, p_text text, p_author uuid) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_feedback(p_code text, p_unit text, p_id uuid, p_text text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit_ro(p_code, p_unit); a record; t text := left(trim(coalesce(p_text, '')), 2000); v uuid;
begin
  select x.slot, x.member_id, x.problem_id, d.id day_id into a
    from public.prac_assign x join public.prac_days d on d.id = x.day_id where x.id = p_id and d.unit = u;
  if not found then return false; end if;
  select id into v from public.prac_fb
   where day_id = a.day_id and slot = a.slot and member_id = a.member_id and problem_id = a.problem_id
     and author_id is null and created_at > now() - interval '30 minutes' order by created_at desc limit 1;
  if t = '' then
    if v is not null then delete from public.prac_fb where id = v; end if;
  elsif v is not null then
    update public.prac_fb set text = t, updated_at = now() where id = v;
  else
    insert into public.prac_fb (unit, day_id, slot, member_id, problem_id, text) values (u, a.day_id, a.slot, a.member_id, a.problem_id, t);
  end if;
  return true;
end $function$;
revoke all on function public.prac_feedback(p_code text, p_unit text, p_id uuid, p_text text) from public, anon, authenticated;
grant execute on function public.prac_feedback(p_code text, p_unit text, p_id uuid, p_text text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_gen_code()
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare a text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; c text;
begin
  loop
    c := '';
    for i in 1..6 loop c := c || substr(a, 1 + floor(random() * length(a))::int, 1); end loop;
    exit when not exists (select 1 from public.leaders where code = c)
          and not exists (select 1 from public.admins where code = c)
          and not exists (select 1 from public.prac_codes where code = c);
  end loop;
  return c;
end $function$;
revoke all on function public.prac_gen_code() from public, anon, authenticated;
grant execute on function public.prac_gen_code() to service_role;
CREATE OR REPLACE FUNCTION public.prac_load(p_code text, p_unit text DEFAULT NULL::text)
 RETURNS json
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit_ro(p_code, p_unit);
        v_member boolean := exists (select 1 from public.prac_codes where code = upper(trim(p_code)));
begin
  return json_build_object(
    'unit', u,
    'role', case when v_member then 'member' else 'leader' end,
    'member_code', case when v_member then null else (select code from public.prac_codes where unit = u) end,
    'teams', (select coalesce(json_agg(team order by team), '[]') from public.leaders where coalesce(unit, team) = u),
    'members', (select coalesce(json_agg(m order by m.sort, m.created_at), '[]') from public.prac_members m where m.unit = u),
    'problems', (select coalesce(json_agg(p order by p.type, p.no), '[]') from public.prac_problems p where p.unit = u),
    'days', (select coalesce(json_agg(json_build_object(
                'id', d.id, 'date', d.date, 'slots', d.slots, 'problem_set', d.problem_set, 'skipped', d.skipped, 'cfg', d.cfg,
                'assigns', (select coalesce(json_agg(a order by a.slot, a.grp, a.ord), '[]') from public.prac_assign a where a.day_id = d.id)
              ) order by d.date), '[]') from public.prac_days d where d.unit = u),
    'logs', (select coalesce(json_agg(g order by g.date, g.created_at), '[]') from public.prac_logs g where g.unit = u),
    'fbs', (select coalesce(json_agg(f order by f.created_at), '[]') from public.prac_fb f where f.unit = u)
  );
end $function$;
revoke all on function public.prac_load(p_code text, p_unit text) from public, anon, authenticated;
grant execute on function public.prac_load(p_code text, p_unit text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_reset_code(p_code text, p_unit text DEFAULT NULL::text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit(p_code, p_unit); c text := public.prac_gen_code();
begin
  insert into public.prac_codes (unit, code) values (u, c) on conflict (unit) do update set code = excluded.code;
  return c;
end $function$;
revoke all on function public.prac_reset_code(p_code text, p_unit text) from public, anon, authenticated;
grant execute on function public.prac_reset_code(p_code text, p_unit text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_save_day(p_code text, p_unit text, p_date date, p_slots integer, p_set uuid[], p_assigns json, p_cfg jsonb DEFAULT NULL::jsonb)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit(p_code, p_unit); v_day uuid; x json;
begin
  insert into public.prac_days (unit, date, slots, problem_set, cfg) values (u, p_date, p_slots, coalesce(p_set, '{}'), coalesce(p_cfg, '{}'))
  on conflict (unit, date) do update set slots = excluded.slots, problem_set = excluded.problem_set,
     cfg = case when p_cfg is null then public.prac_days.cfg else excluded.cfg end, updated_at = now()
  returning id into v_day;
  delete from public.prac_assign where day_id = v_day;
  for x in select * from json_array_elements(coalesce(p_assigns, '[]')) loop
    if not exists (select 1 from public.prac_members where id = (x->>'member_id')::uuid and unit = u)
       or not exists (select 1 from public.prac_problems where id = (x->>'problem_id')::uuid and unit = u) then
      raise exception 'BAD_ITEM';
    end if;
    insert into public.prac_assign (day_id, slot, grp, ord, member_id, problem_id)
    values (v_day, (x->>'slot')::int, (x->>'grp')::int, coalesce((x->>'ord')::int, 1), (x->>'member_id')::uuid, (x->>'problem_id')::uuid);
  end loop;
  return public.prac_load(p_code, p_unit);
end $function$;
revoke all on function public.prac_save_day(p_code text, p_unit text, p_date date, p_slots integer, p_set uuid[], p_assigns json, p_cfg jsonb) from public, anon, authenticated;
grant execute on function public.prac_save_day(p_code text, p_unit text, p_date date, p_slots integer, p_set uuid[], p_assigns json, p_cfg jsonb) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_save_members(p_code text, p_unit text, p_items json)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit(p_code, p_unit); x json; keep uuid[] := '{}'; v_id uuid;
begin
  for x in select * from json_array_elements(coalesce(p_items, '[]')) loop
    v_id := nullif(x->>'id', '')::uuid;
    if v_id is not null and exists (select 1 from public.prac_members where id = v_id and unit = u) then
      update public.prac_members set name = trim(x->>'name'), active = coalesce((x->>'active')::boolean, true), sort = coalesce((x->>'sort')::int, 0) where id = v_id;
    else
      insert into public.prac_members (unit, name, active, sort)
      values (u, trim(x->>'name'), coalesce((x->>'active')::boolean, true), coalesce((x->>'sort')::int, 0)) returning id into v_id;
    end if;
    keep := keep || v_id;
  end loop;
  update public.prac_members m set active = false
   where m.unit = u and not (m.id = any(keep)) and (exists (select 1 from public.prac_assign a where a.member_id = m.id) or exists (select 1 from public.prac_logs g where g.member_id = m.id));
  delete from public.prac_members m
   where m.unit = u and not (m.id = any(keep)) and not (exists (select 1 from public.prac_assign a where a.member_id = m.id) or exists (select 1 from public.prac_logs g where g.member_id = m.id));
  return public.prac_load(p_code, p_unit);
end $function$;
revoke all on function public.prac_save_members(p_code text, p_unit text, p_items json) from public, anon, authenticated;
grant execute on function public.prac_save_members(p_code text, p_unit text, p_items json) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_save_problems(p_code text, p_unit text, p_items json)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit(p_code, p_unit); x json; keep uuid[] := '{}'; v_id uuid; v_type text; v_no int;
begin
  update public.prac_problems set no = no + 50 where unit = u and no <= 49;
  for x in select * from json_array_elements(coalesce(p_items, '[]')) loop
    v_id := nullif(x->>'id', '')::uuid; v_type := upper(trim(x->>'type')); v_no := (x->>'no')::int;
    if v_id is not null and exists (select 1 from public.prac_problems where id = v_id and unit = u) then
      update public.prac_problems set type = v_type, no = v_no, name = coalesce(trim(x->>'name'), ''), related = coalesce(trim(x->>'related'), related), active = coalesce((x->>'active')::boolean, true) where id = v_id;
    else
      insert into public.prac_problems (unit, type, no, name, related, active)
      values (u, v_type, v_no, coalesce(trim(x->>'name'), ''), coalesce(trim(x->>'related'), ''), coalesce((x->>'active')::boolean, true)) returning id into v_id;
    end if;
    keep := keep || v_id;
  end loop;
  delete from public.prac_problems p
   where p.unit = u and not (p.id = any(keep)) and not exists (select 1 from public.prac_assign a where a.problem_id = p.id) and not exists (select 1 from public.prac_logs g where g.problem_id = p.id);
  update public.prac_problems p set active = false
   where p.unit = u and not (p.id = any(keep));
  return public.prac_load(p_code, p_unit);
end $function$;
revoke all on function public.prac_save_problems(p_code text, p_unit text, p_items json) from public, anon, authenticated;
grant execute on function public.prac_save_problems(p_code text, p_unit text, p_items json) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_save_related(p_code text, p_unit text, p_items json)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit_ro(p_code, p_unit); x json;
begin
  for x in select * from json_array_elements(coalesce(p_items, '[]')) loop
    update public.prac_problems set related = left(trim(coalesce(x->>'related', '')), 4000)
     where id = (x->>'id')::uuid and unit = u;
  end loop;
  return public.prac_load(p_code, p_unit);
end $function$;
revoke all on function public.prac_save_related(p_code text, p_unit text, p_items json) from public, anon, authenticated;
grant execute on function public.prac_save_related(p_code text, p_unit text, p_items json) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_skip(p_code text, p_unit text, p_day uuid, p_slot integer, p_skip boolean)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u text := public.prac_unit(p_code, p_unit);
begin
  update public.prac_days set skipped = case when p_skip then array(select distinct unnest(skipped || p_slot) order by 1)
                                             else array_remove(skipped, p_slot) end
   where id = p_day and unit = u;
  return found;
end $function$;
revoke all on function public.prac_skip(p_code text, p_unit text, p_day uuid, p_slot integer, p_skip boolean) from public, anon, authenticated;
grant execute on function public.prac_skip(p_code text, p_unit text, p_day uuid, p_slot integer, p_skip boolean) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.prac_unit(p_code text, p_unit text)
 RETURNS text
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_team text; v_day int; v_unit text;
begin
  if exists (select 1 from public.admins where code = upper(trim(p_code))) then
    v_unit := upper(trim(coalesce(p_unit, '')));
    if not exists (select 1 from public.leaders where coalesce(unit, team) = v_unit) then raise exception 'BAD_TEAM'; end if;
    return v_unit;
  end if;
  select team, exam_day, coalesce(unit, team) into v_team, v_day, v_unit from public.leaders where code = upper(trim(p_code));
  if v_team is null then raise exception 'NOT_LEADER'; end if;
  if not public.prac_day_ok(v_day) then raise exception 'PRAC_CLOSED'; end if;
  return v_unit;
end $function$;
revoke all on function public.prac_unit(p_code text, p_unit text) from public, anon, authenticated;
grant execute on function public.prac_unit(p_code text, p_unit text) to service_role;
CREATE OR REPLACE FUNCTION public.prac_unit_ro(p_code text, p_unit text)
 RETURNS text
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_unit text;
begin
  select unit into v_unit from public.prac_codes where code = upper(trim(p_code));
  if v_unit is not null then
    if not exists (select 1 from public.leaders where coalesce(unit, team) = v_unit and public.prac_day_ok(exam_day)) then
      raise exception 'PRAC_CLOSED';
    end if;
    return v_unit;
  end if;
  return public.prac_unit(p_code, p_unit);
end $function$;
revoke all on function public.prac_unit_ro(p_code text, p_unit text) from public, anon, authenticated;
grant execute on function public.prac_unit_ro(p_code text, p_unit text) to service_role;
CREATE OR REPLACE FUNCTION public.rpc_guard()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_role text; v_ip text; v_path text; v_n int; v_ro boolean;
begin
  v_role := coalesce(current_setting('request.jwt.claims', true)::json->>'role', 'anon');
  if v_role = 'service_role' then return; end if;
  v_ip := public._client_ip();
  if v_ip is null then return; end if;
  v_path := coalesce(current_setting('request.path', true), '');

  select count(*) into v_n from public.rpc_hits where ip = v_ip and at > now() - interval '60 seconds';
  if v_n >= 150 then
    raise sqlstate 'PGRST' using message = '{"code":"429","message":"요청이 너무 많습니다. 잠시 후 다시 시도해 주세요."}';
  end if;

  -- GET 요청은 읽기 전용 트랜잭션이라 기록 불가 → 쓰기 가능한 요청(POST rpc 등)만 기록
  v_ro := current_setting('transaction_read_only', true) = 'on';
  if not v_ro then
    insert into public.rpc_hits(ip, path) values (v_ip, v_path);
    if random() < 0.02 then
      delete from public.rpc_hits where at < now() - interval '2 hours';
    end if;
  end if;
exception when others then
  -- 훅 자체 오류로 서비스가 멈추면 안 됨: 429 외의 예외는 삼킴
  if sqlstate = 'PGRST' then raise; end if;
  return;
end $function$;
revoke all on function public.rpc_guard() from public, anon, authenticated;
grant execute on function public.rpc_guard() to service_role, anon, authenticated;
CREATE OR REPLACE FUNCTION public.set_kit(p_code text, p_id text, p_status text, p_who text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_team text; v_admin boolean;
begin
  v_admin := exists (select 1 from public.admins where code = upper(trim(p_code)));
  select team into v_team from public.leaders where code = upper(trim(p_code));
  if v_team is null and not v_admin then raise exception 'NOT_LEADER'; end if;
  if p_status not in ('in','out') then raise exception 'BAD_STATUS'; end if;
  update public.kits
     set status = p_status,
         who = case when p_status = 'out'
                    then coalesce(nullif(trim(p_who),''), case when v_admin then '관리자' else v_team || '조' end)
                    else '' end,
         at = now()
   where id = p_id;
  return found;
end $function$;
revoke all on function public.set_kit(p_code text, p_id text, p_status text, p_who text) from public, anon, authenticated;
grant execute on function public.set_kit(p_code text, p_id text, p_status text, p_who text) to anon, authenticated, service_role;
CREATE OR REPLACE FUNCTION public.team_closed(p_team text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(
    (select t.closed from public.day_tiers t join public.leaders l on l.team = p_team
      where t.from_day > 0 and l.exam_day between t.from_day and t.to_day order by t.from_day limit 1),
    (select closed from public.day_tiers where from_day = 0 limit 1), false);
$function$;
revoke all on function public.team_closed(p_team text) from public, anon, authenticated;
grant execute on function public.team_closed(p_team text) to service_role;
CREATE OR REPLACE FUNCTION public.tier_min(p_day integer)
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(
    (select team_min from public.day_tiers where from_day > 0 and p_day between from_day and to_day order by from_day limit 1),
    (select team_min from public.day_tiers where from_day = 0 limit 1), 120);
$function$;
revoke all on function public.tier_min(p_day integer) from public, anon, authenticated;
grant execute on function public.tier_min(p_day integer) to service_role;
CREATE OR REPLACE FUNCTION public.unit_cap(p_unit text, p_date date)
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  with tm as (select public.tier_min(l.exam_day) m from public.leaders l where coalesce(l.unit, l.team) = p_unit),
       base as (select coalesce((select sum(m) from tm), 120) m, coalesce((select max(m) from tm), 0) >= 960 unlimited),
       blk as (select coalesce(sum((least(end_min,1380) - greatest(start_min,420)) * cardinality(rooms)), 0) b
                 from public.blocks where date = p_date)
  select case when base.unlimited then 99999
              else (floor(base.m * greatest(0.5, 1 - blk.b::numeric / (6 * 960)) / 30) * 30)::int end
    from base, blk;
$function$;
revoke all on function public.unit_cap(p_unit text, p_date date) from public, anon, authenticated;
grant execute on function public.unit_cap(p_unit text, p_date date) to service_role;
CREATE OR REPLACE FUNCTION public.unit_of(p_team text)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((select unit from public.leaders where team = p_team), p_team);
$function$;
revoke all on function public.unit_of(p_team text) from public, anon, authenticated;
grant execute on function public.unit_of(p_team text) to service_role;
CREATE OR REPLACE FUNCTION public.unit_run(p_unit text, p_date date, p_room integer, p_start integer, p_end integer, p_exclude uuid)
 RETURNS integer
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s int := p_start; e int := p_end; v int;
begin
  loop
    select b.start_min into v from public.bookings b
     where b.date = p_date and b.room = p_room and b.end_min = s and b.id is distinct from p_exclude and public.unit_of(b.team) = p_unit limit 1;
    exit when v is null; s := v;
  end loop;
  loop
    select b.end_min into v from public.bookings b
     where b.date = p_date and b.room = p_room and b.start_min = e and b.id is distinct from p_exclude and public.unit_of(b.team) = p_unit limit 1;
    exit when v is null; e := v;
  end loop;
  return e - s;
end $function$;
revoke all on function public.unit_run(p_unit text, p_date date, p_room integer, p_start integer, p_end integer, p_exclude uuid) from public, anon, authenticated;
grant execute on function public.unit_run(p_unit text, p_date date, p_room integer, p_start integer, p_end integer, p_exclude uuid) to service_role;
CREATE OR REPLACE FUNCTION public.unit_used(p_unit text, p_date date, p_exclude uuid)
 RETURNS numeric
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce(sum(public.charge_min(b.start_min, b.end_min)), 0) from public.bookings b
   where b.date = p_date and b.id is distinct from p_exclude
     and not b.walkin and not b.bonus and b.fixed_id is null
     and public.unit_of(b.team) = p_unit;
$function$;
revoke all on function public.unit_used(p_unit text, p_date date, p_exclude uuid) from public, anon, authenticated;
grant execute on function public.unit_used(p_unit text, p_date date, p_exclude uuid) to service_role;
CREATE OR REPLACE FUNCTION public.update_booking(p_code text, p_id uuid, p_date date, p_room integer, p_start integer, p_dur integer, p_day text, p_content text, p_kits text[], p_team text DEFAULT NULL::text, p_kit_times jsonb DEFAULT NULL::jsonb)
 RETURNS bookings
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_team text; v_admin boolean; b public.bookings; v_row public.bookings;
  v_now timestamp := now() at time zone 'Asia/Seoul';
  v_nowmin int := extract(hour from v_now)::int * 60 + extract(minute from v_now)::int;
  v_locked boolean := false; v_moved boolean; v_walk boolean := false;
begin
  v_admin := exists (select 1 from public.admins where code = upper(trim(p_code)));
  if not v_admin then
    select team into v_team from public.leaders where code = upper(trim(p_code));
    if v_team is null then raise exception 'NOT_LEADER'; end if;
  end if;

  select * into b from public.bookings where id = p_id for update;
  if not found then raise exception 'NOT_FOUND'; end if;
  v_moved := p_date <> b.date or p_room <> b.room or p_start <> b.start_min or p_start + p_dur <> b.end_min;

  if v_admin then
    v_team := coalesce(nullif(upper(trim(p_team)), ''), b.team);
    if not exists (select 1 from public.leaders where team = v_team) then raise exception 'BAD_TEAM'; end if;
  else
    if b.team <> v_team then raise exception 'NOT_YOURS'; end if;
    if b.date < v_now::date or (b.date = v_now::date and b.end_min <= v_nowmin) then raise exception 'ENDED'; end if;
    v_locked := b.fixed_id is not null or (b.date = v_now::date and b.start_min <= v_nowmin);
    if v_locked and v_moved then
      if b.fixed_id is not null then raise exception 'FIXED_TIME'; else raise exception 'STARTED'; end if;
    end if;
    if not v_locked then
      if p_date < v_now::date or (p_date = v_now::date and p_start <= v_nowmin) then raise exception 'PAST'; end if;
      if p_date > public.last_bookable_for(v_team) and p_date <> b.date then raise exception 'TOO_FAR'; end if;
    end if;
    v_walk := public.is_walkin(p_date, p_start);
  end if;

  if p_dur is null or p_dur < 30 or p_dur % 30 <> 0 then raise exception 'BAD_DURATION'; end if;
  if not v_admin and not v_locked and p_dur not in (60,120,180) and p_dur <> b.end_min - b.start_min then raise exception 'BAD_DURATION'; end if;
  if p_start < 420 or p_start + p_dur > 1380 then raise exception 'BAD_RANGE'; end if;

  if not v_admin and not v_locked and v_moved then
    if exists (select 1 from public.blocks k
               where k.date = p_date and p_room = any(k.rooms)
                 and int4range(k.start_min,k.end_min) && int4range(p_start,p_start+p_dur)) then
      raise exception 'BLOCKED';
    end if;
    perform public.check_unit_limits(v_team, p_date, p_room, p_start, p_start + p_dur, b.id, v_walk);
  end if;
  if p_room <> b.room and exists (select 1 from public.rooms where room = p_room and not open) then
    raise exception 'ROOM_CLOSED';
  end if;
  if not public.kit_times_ok(p_kits, p_kit_times, p_start, p_start + p_dur) then raise exception 'BAD_KIT_TIME'; end if;
  if public.kit_conflict(p_date, p_kits, p_kit_times, p_start, p_start + p_dur, b.id) then raise exception 'KIT_TAKEN'; end if;

  update public.bookings
     set date = p_date, room = p_room, start_min = p_start, end_min = p_start + p_dur,
         day_label = coalesce(p_day,''), team = v_team, content = coalesce(p_content,''),
         kits = coalesce(p_kits,'{}'), kit_times = public.kit_times_norm(p_kits, p_kit_times, p_start, p_start + p_dur),
         walkin = case when v_moved then (v_walk and not v_admin) else b.walkin end
   where id = b.id
  returning * into v_row;
  return v_row;
end $function$;
revoke all on function public.update_booking(p_code text, p_id uuid, p_date date, p_room integer, p_start integer, p_dur integer, p_day text, p_content text, p_kits text[], p_team text, p_kit_times jsonb) from public, anon, authenticated;
grant execute on function public.update_booking(p_code text, p_id uuid, p_date date, p_room integer, p_start integer, p_dur integer, p_day text, p_content text, p_kits text[], p_team text, p_kit_times jsonb) to anon, authenticated, service_role;
alter publication supabase_realtime add table public.blocks, public.bookings, public.day_tiers, public.fixed_slots, public.kits, public.meal_windows, public.open_dates, public.open_offsets, public.rooms, public.rule_cfg, public.settings, public.units;
