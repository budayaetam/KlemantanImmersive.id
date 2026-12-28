-- Jalankan sekali di Supabase: SQL Editor, New query, tempel semua, Run.
-- WAJIB: ganti GANTI-PIN-INI di baris paling bawah dengan PIN-mu sendiri, minimal 8 karakter.
create extension if not exists pgcrypto with schema extensions;
create table public.agen_slot(slot int primary key check(slot between 1 and 4), kode text unique not null, draf jsonb, tayang jsonb);
create table public.agen_setelan(id int primary key default 1 check(id=1), pin text not null, terkunci boolean not null default false);
create table public.agen_unggah(folder uuid primary key default gen_random_uuid(), slot int not null, dibuat timestamptz not null default now());
alter table public.agen_slot enable row level security;
alter table public.agen_setelan enable row level security;
alter table public.agen_unggah enable row level security;
revoke all on public.agen_slot, public.agen_setelan, public.agen_unggah from anon, authenticated;

create function public.agen_tayang() returns table(slot int, data jsonb) language sql stable security definer set search_path='' as
$$ select s.slot, s.tayang from public.agen_slot s order by s.slot $$;

create function public.agen_cek(p_kode text) returns int language plpgsql security definer set search_path='' as $$
declare v int; begin
 if (select terkunci from public.agen_setelan) then raise exception 'Pengiriman sudah ditutup.'; end if;
 select slot into v from public.agen_slot where kode=upper(trim(p_kode));
 if v is null then perform pg_sleep(0.5); raise exception 'Kode kelompok tidak cocok.'; end if;
 return v; end $$;

create function public.agen_mulai(p_kode text) returns uuid language plpgsql security definer set search_path='' as $$
declare v int := public.agen_cek(p_kode); f uuid; begin
 if (select count(*) from public.agen_unggah where slot=v) >= 25 then raise exception 'Jatah kirim kelompok ini habis. Hubungi asisten.'; end if;
 insert into public.agen_unggah(slot) values(v) returning folder into f; return f; end $$;

create function public.agen_boleh(p_nama text) returns boolean language sql stable security definer set search_path='' as
$$ select exists(select 1 from public.agen_unggah where folder::text||'/karya.glb'=p_nama and dibuat>now()-interval '30 minutes') $$;

create function public.agen_kirim(p_kode text, p_folder uuid, p_data jsonb) returns void language plpgsql security definer set search_path='' as $$
declare v int := public.agen_cek(p_kode); k jsonb := p_data->'kuat'; t jsonb := p_data->'t'; begin
 if not exists(select 1 from public.agen_unggah where folder=p_folder and slot=v)
  or not exists(select 1 from storage.objects where bucket_id='karya' and name=p_folder::text||'/karya.glb') then raise exception 'File 3D belum terunggah. Coba kirim lagi.'; end if;
 update public.agen_slot set draf=jsonb_build_object('path',p_folder::text||'/karya.glb','nama',left(p_data->>'nama',40),'benda',left(p_data->>'benda',60),'cerita',left(p_data->>'cerita',280),
  'kuat',jsonb_build_array(left(k->>0,70),left(k->>1,70),left(k->>2,70)),
  't',jsonb_build_object('terang',least(greatest(coalesce((t->>'terang')::numeric,1),0.1),2),'sorot',least(greatest(coalesce((t->>'sorot')::numeric,0.4),0),2.5),'arah',coalesce((t->>'arah')::numeric,35),'tinggi',coalesce((t->>'tinggi')::numeric,35),'lampu',left(t->>'lampu',7),'skala',least(greatest((t->>'skala')::numeric,0.4),1.8),'rx',(t->>'rx')::numeric,'ry',(t->>'ry')::numeric,'rz',(t->>'rz')::numeric,
   'efek',left(t->>'efek',12),'cahaya',left(t->>'cahaya',12),'gerak',left(t->>'gerak',12),'warna',left(t->>'warna',7),'cincin',coalesce((t->>'cincin')::boolean,false))) where slot=v; end $$;

create function public.agen_admin(p_pin text, p_aksi text default 'lihat', p_slot int default null)
returns table(slot int, kode text, draf jsonb, tayang jsonb, terkunci boolean) language plpgsql security definer set search_path='' as $$
#variable_conflict use_column
begin
 if not exists(select 1 from public.agen_setelan where pin=extensions.crypt(p_pin,pin)) then perform pg_sleep(1); raise exception 'PIN salah.'; end if;
 if p_aksi='setujui' then update public.agen_slot a set tayang=a.draf, draf=null where a.slot=p_slot and a.draf is not null;
 elsif p_aksi='tolak' then update public.agen_slot a set draf=null where a.slot=p_slot;
 elsif p_aksi='turunkan' then update public.agen_slot a set tayang=null where a.slot=p_slot;
 elsif p_aksi in ('kunci','buka') then update public.agen_setelan set terkunci=(p_aksi='kunci') where id=1; end if;
 return query select a.slot,a.kode,a.draf,a.tayang,s.terkunci from public.agen_slot a cross join public.agen_setelan s order by a.slot; end $$;

revoke execute on function public.agen_tayang(), public.agen_cek(text), public.agen_mulai(text), public.agen_boleh(text), public.agen_kirim(text,uuid,jsonb), public.agen_admin(text,text,int) from public;
grant execute on function public.agen_tayang(), public.agen_cek(text), public.agen_mulai(text), public.agen_boleh(text), public.agen_kirim(text,uuid,jsonb), public.agen_admin(text,text,int) to anon;

insert into storage.buckets(id,name,public,file_size_limit) values('karya','karya',true,26214400);
create policy "agen unggah karya" on storage.objects for insert to anon with check(bucket_id='karya' and public.agen_boleh(name));

insert into public.agen_slot(slot,kode) select i, (array['KARST','SUNGAI','TEWET','KARIM'])[i]||'-'||upper(substr(encode(extensions.gen_random_bytes(4),'hex'),1,5)) from generate_series(1,4) i;

do $$ declare p text := 'GANTI-PIN-INI'; begin
 if p='GANTI-PIN-'||'INI' or length(p)<8 then raise exception 'Ganti dulu PIN di baris paling bawah, minimal 8 karakter.'; end if;
 insert into public.agen_setelan(pin) values(extensions.crypt(p,extensions.gen_salt('bf'))); end $$;
