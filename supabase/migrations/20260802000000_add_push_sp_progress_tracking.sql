create table public.push_sp_log (
  id uuid primary key default gen_random_uuid(),
  tahun text not null,
  jenis_pentaksiran text not null,
  status text not null default 'MENUNGGU'
    check (status in ('MENUNGGU','SEDANG_PROSES','SELESAI','SELESAI_DENGAN_RALAT','GAGAL')),
  jumlah_tapak integer not null default 0 check (jumlah_tapak >= 0),
  siap integer not null default 0 check (siap >= 0),
  berjaya integer not null default 0 check (berjaya >= 0),
  gagal integer not null default 0 check (gagal >= 0),
  ralat jsonb not null default '[]'::jsonb,
  dimulakan_pada timestamptz not null default now(),
  dikemaskini_pada timestamptz not null default now(),
  selesai_pada timestamptz,
  check (siap <= jumlah_tapak),
  check (berjaya + gagal = siap)
);

create index push_sp_log_terkini_idx
  on public.push_sp_log (tahun, jenis_pentaksiran, dimulakan_pada desc);

alter table public.push_sp_log enable row level security;
revoke all on table public.push_sp_log from anon, authenticated, public;
grant select on table public.push_sp_log to anon, authenticated;
grant all on table public.push_sp_log to service_role;

create policy "jpn_baca_push_sp_log"
  on public.push_sp_log for select
  to anon, authenticated
  using (true);
