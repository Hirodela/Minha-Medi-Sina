create database minha_medi_sina;
use minha_medi_sina;

create table usuario (
    id int not null auto_increment primary key,
    nome varchar(80) not null,
    email varchar(120) not null unique,
    senha varchar(100) not null,
    foto_perfil varchar(255),
    fk_admin int,
    foreign key (fk_admin) references usuario(id)
);

create table post (
    id int not null auto_increment primary key,
    titulo varchar(120) not null,
    descricao text not null,
    data_lembranca date not null,
    categoria varchar(50) not null,
    foto varchar(255),
    fk_usuario int not null,
    foreign key (fk_usuario) references usuario(id)
);

create table curtida (
    fk_usuario int not null,
    fk_post int not null,
    primary key (fk_usuario, fk_post),
    foreign key (fk_usuario) references usuario(id),
    foreign key (fk_post) references post(id)
);

create table comentario (
    id int not null auto_increment primary key,
    texto varchar(500) not null,
    dt_comentario datetime default current_timestamp,
    fk_usuario int not null,
    fk_post int not null,
    foreign key (fk_usuario) references usuario(id),
    foreign key (fk_post) references post(id)
);

create table config_casal (
    id int not null default 1 primary key,
    sobre_titulo varchar(160) not null,
    sobre_texto text not null,
    sobre_assinatura varchar(160) not null,
    musica_url varchar(255),
    musica_nome varchar(120)
);

create table sonho_casal (
    id int not null auto_increment primary key,
    titulo varchar(180) not null,
    realizado tinyint(1) default 0,
    fk_usuario int,
    foreign key (fk_usuario) references usuario(id)
);

create table lugar_casal (
    id int not null auto_increment primary key,
    nome varchar(120) not null,
    tipo varchar(60) not null,
    nota varchar(255) not null,
    visitado tinyint(1) default 0,
    fk_usuario int,
    foreign key (fk_usuario) references usuario(id)
);

create table capitulo_historia (
    id int not null auto_increment primary key,
    etiqueta varchar(50) not null,
    titulo varchar(120) not null,
    descricao text not null,
    fk_usuario int,
    foreign key (fk_usuario) references usuario(id)
);

insert into usuario values
(default, 'Giovana', 'giovana@amor.com', '123456', null, null),
(default, 'Vitor', 'vitorhiro.tsu@gmail.com', 'Vitor0412!', null, null);

insert into config_casal values
(1, 'Quem é a Giovana pelos meus olhos ♡', 'Falar sobre a Giovana é falar sobre a pessoa que deu um novo norte à minha vida. É aquela pessoa de quem eu sinto falta 24 horas por dia, e que, só por estar ao meu lado, consegue fazer qualquer dia ficar mil vezes melhor. Ela é o tipo de pessoa que consegue ser linda por fora, mas que é ainda mais extraordinária por dentro. O jeito que ela trata as pessoas, a forma como se importa com quem está ao seu redor e a pessoa incrível que ela é fariam qualquer um se apaixonar. Para mim, o melhor lugar do mundo sempre vai ser ao lado dela. Não importa se estamos aqui na pracinha, em algum lugar qualquer ou do outro lado do mundo. Se eu estiver com ela, já é o lugar certo. Que a gente continue colecionando momentos, risadas e histórias juntos. E, acima de tudo, que os drones nunca parem de brilhar!', 'Com todo o meu amor e admiração, sempre seu ♡', null, null);

create view vw_post_completo as
select post.id,
       post.fk_usuario as idUsuario,
       usuario.nome as autor,
       post.titulo,
       post.descricao,
       date_format(post.data_lembranca, '%Y-%m-%d') as dataLembranca,
       post.categoria,
       post.foto,
       (select count(*)
        from curtida
        where curtida.fk_post = post.id) as totalCurtidas,
       (select count(*)
        from comentario
        where comentario.fk_post = post.id) as totalComentarios
from post
join usuario
on post.fk_usuario = usuario.id;

create view vw_dashboard_kpis as
select
    (select count(*) from post) as totalPosts,
    (select count(*) from curtida) as totalCurtidas,
    (select count(*) from comentario) as totalComentarios,
    (select count(*) from sonho_casal) as totalSonhos,
    (select count(*) from sonho_casal where realizado = 1) as sonhosRealizados,
    (select count(*) from lugar_casal) as totalLugares,
    (select count(*) from lugar_casal where visitado = 1) as lugaresVisitados;

create view vw_metricas_categoria as
select vw_post_completo.categoria,
       count(*) as totalPosts,
       sum(vw_post_completo.totalCurtidas) as totalCurtidas,
       sum(vw_post_completo.totalComentarios) as totalComentarios
from vw_post_completo
group by vw_post_completo.categoria;