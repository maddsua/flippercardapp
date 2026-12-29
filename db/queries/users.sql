-- name: InsertUser :one
insert into users (
	id,
	created_at,
	name,
	password_hash,
	permissions
) values (
	sqlc.arg(id),
	sqlc.arg(created_at),
	sqlc.arg(name),
	sqlc.arg(password_hash),
	sqlc.arg(permissions)
) returning *;

-- name: GetUserByID :one
select * from users
where id = sqlc.arg(id);

-- name: GetUserByName :one
select * from users
where name = sqlc.arg(name);

-- name: SetUserPassword :one
update users
	set password_hash = sqlc.arg(password_hash)
where id = sqlc.arg(id)
returning *;

-- name: SetUserPermissions :one
update users
	set permissions = sqlc.arg(permissions)
where id = sqlc.arg(id)
returning *;

-- name: DeleteUser :execrows
delete from users
where id = sqlc.arg(id);

-- name: GetUserPermissions :one
select permissions from users
where id = sqlc.arg(id);

-- name: GetUsersBatch :many
select * from users
where (sqlc.narg(id_filter) is null or id in (
	select value from json_each(sqlc.narg(id_filter))
))
group by id
order by created_at desc
limit sqlc.arg(limit) offset sqlc.arg(offset);
