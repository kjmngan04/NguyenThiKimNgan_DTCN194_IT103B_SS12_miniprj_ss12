create database miniprj_ss12;
use miniprj_ss12;

create table users (
    user_id int primary key auto_increment,
    username varchar(50) not null unique,
    password varchar(255) not null,
    email varchar(100) not null unique,
    created_at datetime default current_timestamp
);

create table posts (
    post_id int primary key auto_increment,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (user_id) references users(user_id) ON DELETE CASCADE
);

create table comments (
    comment_id int primary key auto_increment,
    post_id int,
    user_id int,
    content text not null,
    created_at datetime default current_timestamp,
    foreign key (post_id) references posts(post_id) ON DELETE CASCADE,
    foreign key (user_id) references users(user_id) ON DELETE CASCADE
);

create table friends (
    user_id int,
    friend_id int,
    status varchar(20),
    primary key (user_id, friend_id),
    check(status IN ('pending','accepted')),
    foreign key (user_id) references users(user_id) ON DELETE CASCADE,
    foreign key (friend_id) references users(user_id) ON DELETE CASCADE
);

create table likes (
    user_id int,
    post_id int,
    primary key (user_id, post_id),
    foreign key (user_id) references users(user_id) ON DELETE CASCADE,
    foreign key (post_id) references posts(post_id) ON DELETE CASCADE
);

insert into users(username, password, email)
values
('ngan', '123456', 'ngan@gmail.com'),
('an', '123456', 'an@gmail.com'),
('minh', '123456', 'minh@gmail.com');

insert into posts(user_id, content)
values
(1, 'Xin chao moi nguoi'),
(2, 'Hom nay troi dep'),
(1, 'Dang hoc SQL');

insert into comments(post_id, user_id, content)
values
(1, 2, 'Bai viet hay'),
(1, 3, 'Chao ban'),
(2, 1, 'Dung vay');

insert into likes(user_id, post_id)
values
(1, 2),
(2, 1),
(3, 1);

-- REQ-06: Tối ưu hóa Newsfeed
create index idx_post_created_at on posts(created_at);

-- REQ-01: Hiển thị hồ sơ người dùng an toàn
create view vw_userinfo as
select user_id, username, email, created_at
from users;

select * from vw_userinfo;

-- REQ-02: Báo cáo tương tác bài viết
create view vw_poststatistics as
select p.post_id, p.content, u.username,count(distinct l.user_id) as total_likes,
count(distinct c.comment_id) as total_comments
from posts p
left join users u on p.user_id = u.user_id
left join likes l on p.post_id = l.post_id
left join comments c on p.post_id = c.post_id
group by p.post_id, p.content, u.username;

select * from vw_poststatistics;

-- REQ-03: Đăng ký người dùng mới 
delimiter //
create procedure register_user(in p_username varchar(50), in p_password varchar(255), in p_email varchar(100))
begin
if exists (select 1 from Users where email = p_email) then
select 'Email đã được sử dụng' as message;
else
insert into Users(username, password, email)
values (p_username, p_password, p_email);
select 'Đăng ký thành công' as message;
end if;
end //
delimiter ;

-- ta test thử email chưa tồn tại
call register_user('hoa','123456','hoa@gmail.com');

-- ta test thử email tồn tại rồi
call register_user('test','123456','ngan@gmail.com');

-- REQ-04: Đăng bài viết mới 
delimiter //
create procedure create_post(in p_user_id int,in p_content text
)
begin
insert into posts(user_id, content)
values(p_user_id, p_content);
select last_insert_id() as new_post_id;
end //
delimiter ;

call create_post(1,'abcd');

-- REQ-05: Lấy danh sách bạn bè phân trang
delimiter //
create procedure get_friend_list(in p_user_id int,in p_limit_num int,in p_offset_num int)
begin
select u.username,u.email
from friends f
join users u on f.friend_id = u.user_id
where f.user_id = p_user_id
and f.status = 'accepted'
limit p_limit_num
offset p_offset_num;
end //
delimiter ;

call get_friend_list(1, 10, 0);


