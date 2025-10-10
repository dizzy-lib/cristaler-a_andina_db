-- Eliminar tablas en orden inverso de dependencias
drop table asignacion_turno cascade constraints;
drop table orden_mantencion cascade constraints;
drop table maquina cascade constraints;
drop table planta cascade constraints;
drop table comuna cascade constraints;
drop table region cascade constraints;
drop table turno cascade constraints;
drop table trabajador cascade constraints;
drop table salud cascade constraints;
drop table afp cascade constraints;

-- Eliminar secuencia
drop sequence seq_region;

-- Crear tablas
create table afp (
   cod_afp numeric(2) not null,
   nombre  varchar2(25) not null,
   constraint afp_pk primary key ( cod_afp ),
   constraint afp_nombre_uk unique ( nombre )
);

create table salud (
   cod_salud numeric(2) not null,
   nombre    varchar2(25) not null,
   constraint salud_pk primary key ( cod_salud ),
   constraint salud_nombre_uk unique ( nombre )
);

create table trabajador (
   cod_trabajador       numeric(3) not null,
   rut                  varchar2(8) not null,
   dv                   char(1) not null,
   p_nombre             varchar2(25) not null,
   s_nombre             varchar2(25),
   apellido_p           varchar2(25) not null,
   apellido_m           varchar2(25) not null,
   fecha_contratacion   date not null,
   sueldo_base          number(10) not null,
   estado               char(1) not null,
   fono                 char(9) not null,
   tipo_trabajador      varchar2(25) not null,
   especialidad         varchar2(25),
   nivel_certificacion  varchar2(25),
   sla                  numeric(4),
   area_responsabilidad varchar2(25),
   max_operarios_sup    numeric(3),
   cat_proceso          varchar2(25),
   supervisor_id        numeric(3) not null,
   cod_afp              numeric(2) not null,
   cod_salud            numeric(2) not null,
   constraint trabajador_pk primary key ( cod_trabajador ),
   constraint supervisor_fk foreign key ( supervisor_id )
      references trabajador ( cod_trabajador ),
   constraint trabajador_afp_fk foreign key ( cod_afp )
      references afp ( cod_afp ),
   constraint trabajador_salud_fk foreign key ( cod_salud )
      references salud ( cod_salud ),
   constraint ck_tipo_trabajador
      check ( tipo_trabajador in ( 'tecnico mantencion',
                                   'jefe de turno',
                                   'operario' ) )
);

create table turno (
   id_turno       char(6) not null,
   nombre_turno   varchar2(25) not null,
   horario_inicio char(5) not null,
   horario_fin    char(5) not null,
   constraint turno_pk primary key ( id_turno ),
   constraint nombre_turno_uk unique ( nombre_turno )
);

create table region (
   id_region     numeric(2) not null,
   nombre_region varchar2(50),
   constraint region_pk primary key ( id_region ),
   constraint region_nombre_uk unique ( nombre_region )
);

create table comuna (
   id_comuna     numeric(4) generated always as identity ( start with 1050 increment by 5 ),
   nombre_comuna varchar2(50) not null,
   id_region     numeric(2) not null,
   constraint comuna_pk primary key ( id_comuna ),
   constraint comuna_region_fk foreign key ( id_region )
      references region ( id_region )
);

create table planta (
   id_planta     numeric(2) not null,
   nombre_planta varchar2(25) not null,
   direccion     varchar2(100) not null,
   id_comuna     numeric(4) not null,
   constraint planta_pk primary key ( id_planta ),
   constraint planta_comuna_fk foreign key ( id_comuna )
      references comuna ( id_comuna )
);

create table maquina (
   nro_maquina   numeric(3) not null,
   id_planta     numeric(2) not null,
   nombre        varchar2(25) not null,
   estado_activo char(1) not null,
   tipo_maquina  varchar2(50) not null,
   constraint maquina_pk primary key ( nro_maquina,
                                       id_planta ),
   constraint maquina_planta_fk foreign key ( id_planta )
      references planta ( id_planta ),
   constraint tipo_maquina_uk unique ( tipo_maquina )
);

create table orden_mantencion (
   orden_id         number generated always as identity,
   fecha_programada date not null,
   fecha_ejecucion  date,
   descripcion      varchar2(250) not null,
   nro_maquina      numeric(3) not null,
   id_planta        numeric(2) not null,
   cod_trabajador   numeric(3) not null,
   constraint orden_mantencion_pk primary key ( orden_id ),
   constraint mantencion_maquina_fk
      foreign key ( id_planta,
                    nro_maquina )
         references maquina ( id_planta,
                              nro_maquina ),
   constraint mantencion_trabajador_fk foreign key ( cod_trabajador )
      references trabajador ( cod_trabajador ),
   constraint ck_fecha_ejecucion
      check ( fecha_ejecucion is null
          or fecha_ejecucion >= fecha_programada )
);

create table asignacion_turno (
   fecha          date not null,
   nro_maquina    number(3) not null,
   cod_trabajador number(3) not null,
   id_planta      number(2) not null,
   id_turno       char(5) not null,
   constraint asign_turno_pk
      primary key ( fecha,
                    id_turno,
                    nro_maquina,
                    cod_trabajador ),
   constraint asign_turno_maquina_fk
      foreign key ( id_planta,
                    nro_maquina )
         references maquina ( id_planta,
                              nro_maquina ),
   constraint asign_turno_trabajador_fk foreign key ( cod_trabajador )
      references trabajador ( cod_trabajador ),
   constraint asign_turno_turno_fk foreign key ( id_turno )
      references turno ( id_turno )
);

-- Secuencia
create sequence seq_region start with 21 increment by 1 nomaxvalue nocache;

-- poblar
insert into region (
   id_region,
   nombre_region
) values ( seq_region.nextval,
           'Región de Valparaíso' );

insert into region (
   id_region,
   nombre_region
) values ( seq_region.nextval,
           'Región Metropolitana' );

insert into comuna (
   nombre_comuna,
   id_region
) values ( 'Quilpué',
           21 );
insert into comuna (
   nombre_comuna,
   id_region
) values ( 'Maipú',
           22 );

insert into planta (
   id_planta,
   nombre_planta,
   direccion,
   id_comuna
) values ( 45,
           'Planta Oriente',
           'Camino Industrial 1234',
           1050 );

insert into planta (
   id_planta,
   nombre_planta,
   direccion,
   id_comuna
) values ( 46,
           'Planta Costa',
           'Av. Vidrieras 890',
           1055 );

insert into turno (
   id_turno,
   nombre_turno,
   horario_inicio,
   horario_fin
) values ( 'M0715',
           'Mañana',
           '07:00',
           '15:00' );

insert into turno (
   id_turno,
   nombre_turno,
   horario_inicio,
   horario_fin
) values ( 'N2307',
           'Noche',
           '23:00',
           '07:00' );

insert into turno (
   id_turno,
   nombre_turno,
   horario_inicio,
   horario_fin
) values ( 'T1523',
           'Tarde',
           '15:00',
           '23:00' );

commit;

-- informe 1
select id_turno,
       nombre_turno,
       horario_inicio,
       horario_fin
  from turno
 where horario_inicio > '20:00'
 order by horario_inicio desc;

 -- informe 2

select id_turno,
       nombre_turno,
       horario_inicio,
       horario_fin
  from turno
 where horario_inicio between '06:00' and '14:59'
 order by horario_inicio asc;