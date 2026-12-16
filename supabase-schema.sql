-- بوابة القسم الجامعية: مخطط Supabase
-- نفّذ هذا الملف مرة واحدة من Supabase Dashboard > SQL Editor.

create extension if not exists pgcrypto;

create table if not exists public.app_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create or replace function public.is_app_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.app_admins where user_id = auth.uid());
$$;

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text default 'إعلان',
  body text not null,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.schedule_items (
  id uuid primary key default gen_random_uuid(),
  weekday text not null,
  weekday_order integer not null default 0,
  subject text not null,
  session_type text not null,
  start_time text not null,
  end_time text,
  location text,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.exams (
  id uuid primary key default gen_random_uuid(),
  subject text not null,
  event_date date not null,
  event_time text,
  notes text,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.resources (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  url text not null,
  icon text default '📄',
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.faqs (
  id uuid primary key default gen_random_uuid(),
  question text not null,
  answer text not null,
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- تحديث updated_at تلقائياً عند التعديل.
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end;
$$;

do $$
declare t text;
begin
  foreach t in array array['announcements','schedule_items','exams','resources','faqs'] loop
    execute format('drop trigger if exists set_updated_at on public.%I', t);
    execute format('create trigger set_updated_at before update on public.%I for each row execute function public.set_updated_at()', t);
  end loop;
end $$;

-- تفعيل RLS على كل الجداول.
alter table public.app_admins enable row level security;
alter table public.announcements enable row level security;
alter table public.schedule_items enable row level security;
alter table public.exams enable row level security;
alter table public.resources enable row level security;
alter table public.faqs enable row level security;

-- المدير يستطيع قراءة سجل صلاحيته فقط. لا توجد سياسة تسمح بإنشاء مدير من الواجهة.
drop policy if exists "admin can read own admin record" on public.app_admins;
create policy "admin can read own admin record" on public.app_admins
for select to authenticated using (user_id = auth.uid());

-- المحتوى المنشور متاح للقراءة العامة؛ كل عمليات الكتابة للمدير المعتمد فقط.
do $$
declare t text;
begin
  foreach t in array array['announcements','schedule_items','exams','resources','faqs'] loop
    execute format('drop policy if exists "public reads published %1$s" on public.%1$I', t);
    execute format('create policy "public reads published %1$s" on public.%1$I for select to anon, authenticated using (is_published = true or public.is_app_admin())', t);
    execute format('drop policy if exists "admin manages %1$s" on public.%1$I', t);
    execute format('create policy "admin manages %1$s" on public.%1$I for all to authenticated using (public.is_app_admin()) with check (public.is_app_admin())', t);
  end loop;
end $$;

-- صلاحيات SQL الأساسية.
grant usage on schema public to anon, authenticated;
grant select on public.announcements, public.schedule_items, public.exams, public.resources, public.faqs to anon, authenticated;
grant insert, update, delete on public.announcements, public.schedule_items, public.exams, public.resources, public.faqs to authenticated;
grant select on public.app_admins to authenticated;
grant execute on function public.is_app_admin() to anon, authenticated;

-- تفعيل Realtime للجداول المعروضة للطلاب.
do $$
declare t text;
begin
  foreach t in array array['announcements','schedule_items','exams','resources','faqs'] loop
    begin
      execute format('alter publication supabase_realtime add table public.%I', t);
    exception when duplicate_object then null;
    end;
  end loop;
end $$;

-- بعد إنشاء حساب المدير من Authentication > Users، أضف UUID الخاص به هكذا:
-- insert into public.app_admins (user_id) values ('ضع-UUID-حساب-المدير-هنا');
-- لا تضف سياسة INSERT إلى app_admins ولا تضع Service Role Key في ملفات الواجهة.
