BuildTrack Admin','admin@buildtrack.demo','admin',true),
         (s1,'Supervisor One','supervisor1@buildtrack.demo','supervisor',true),
         (s2,'Supervisor Two','supervisor2@buildtrack.demo','supervisor',true),
         (s3,'Supervisor Three','supervisor3@buildtrack.demo','supervisor',true)
  on conflict(id) do update set full_name=excluded.full_name,email=excluded.email,role