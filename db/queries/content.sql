-- name: GetDeck :one
select * from decks
where (id = sqlc.arg(id) and (
	sqlc.narg(visibility_filter) is null
		or decks.visibility in (
			select value from json_each(sqlc.narg(visibility_filter))
		)
));

-- name: GetDecksBatch :many
select
	distinct decks.*,
	deck_versions.card_count as size,
	collections.theme_color as collection_theme_color
from decks
	left join deck_versions on deck_versions.id = decks.latest_version_id
	left join collections on collections.id = decks.collection_id
where (sqlc.narg(id_filter) is null or decks.id in (
	select value from json_each(sqlc.narg(id_filter))
)) and (decks.collection_id = sqlc.narg(collection_id)
	or sqlc.narg(collection_id) is null
) and (sqlc.narg(visibility_filter) is null or decks.visibility in (
	select value from json_each(sqlc.narg(visibility_filter))
))
group by decks.id
order by decks.created_at desc
limit sqlc.arg(limit) offset sqlc.arg(offset);

-- name: GetDeckVersion :one
select * from deck_versions
where id = sqlc.arg(version_id) and (deck_id = sqlc.narg(deck_id) or sqlc.narg(deck_id) is null);

-- name: GetDeckVersionsBatch :many
select * from deck_versions
where deck_id = sqlc.arg(deck_id)
order by created_at desc
limit sqlc.arg(limit) offset sqlc.arg(offset);

-- name: GetDeckLatestChronologicVersion :one
select * from deck_versions
where deck_id = sqlc.arg(deck_id)
order by created_at desc
limit 1;

-- name: DeleteDeckVersion :execrows
delete from deck_versions
where id = sqlc.arg(version_id) and deck_id = sqlc.arg(deck_id);

-- name: GetCollection :one
select * from collections
where (id = sqlc.arg(id) and (
	sqlc.narg(visibility_filter) is null
		or collections.visibility in (
			select value from json_each(sqlc.narg(visibility_filter))
		)
));

-- name: GetCollectionBatch :many
select
	collections.*,
	count(decks.id) as size
from collections
	left join decks on decks.collection_id = collections.id
where (sqlc.narg(id_filter) is null or collections.id in (
	select value from json_each(sqlc.narg(id_filter))
)) and (sqlc.narg(visibility_filter) is null or collections.visibility in (
	select value from json_each(sqlc.narg(visibility_filter))
))
group by collections.id
order by collections.created_at desc
limit sqlc.arg(limit) offset sqlc.arg(offset);

-- name: GetCollectionSearchBatch :many
select id, name from collections
where (sqlc.narg(visibility_filter) is null or collections.visibility in (
	select value from json_each(sqlc.narg(visibility_filter))
))
limit sqlc.arg(limit) offset sqlc.arg(offset);

-- name: CollectionNameExists :one
select exists (
	select 1 from collections
	where name = sqlc.arg(name)
);

-- name: InsertCollection :one
insert into collections (
	id,
	created_at,
	updated_at,
	name,
	description,
	visibility
) values (
	sqlc.arg(id),
	sqlc.arg(created_at),
	sqlc.arg(updated_at),
	sqlc.arg(name),
	sqlc.narg(description),
	sqlc.arg(visibility)
) returning *;

-- name: UpdateCollection :one
update collections
set
	updated_at = sqlc.arg(updated_at),
	name = sqlc.arg(name),
	description = sqlc.arg(description),
	visibility = sqlc.arg(visibility),
	theme_color = sqlc.arg(theme_color)
where id = sqlc.arg(id)
returning *;

-- name: UpdateCollectionContentMtime :execrows
update collections
set content_updated_at = (
	select max(created_at) from decks
	where collection_id = sqlc.arg(id)
)
where id = sqlc.arg(id);

-- name: DeckNameExists :one
select count(1) from decks
where lower(name) = lower(sqlc.arg(name))
	and (id != sqlc.narg(deck_id) or sqlc.narg(deck_id) is null);

-- name: UpdateCollectionChildrenVisibility :execrows
update decks
set visibility = sqlc.arg(new_visibility)
where visibility = sqlc.arg(old_visibility)
	and collection_id = sqlc.arg(collection_id);

-- name: CollectionSize :one
select count(decks.id)
from collections
	left join decks on decks.collection_id = collections.id
where collections.id = sqlc.arg(id);

-- name: DeleteCollection :execrows
delete from collections
where id = sqlc.arg(id);

-- name: InsertDeck :one
insert into decks (
	id,
	collection_id,
	created_at,
	updated_at,
	name,
	description,
	visibility
) values (
	sqlc.arg(id),
	sqlc.arg(collection_id),
	sqlc.arg(created_at),
	sqlc.arg(updated_at),
	sqlc.arg(name),
	sqlc.narg(description),
	sqlc.arg(visibility)
) returning *;

-- name: InsertDeckVersion :one
insert into deck_versions (
	id,
	created_at,
	deck_id,
	card_count,
	content,
	label
) values (
	sqlc.arg(id),
	sqlc.arg(created_at),
	sqlc.arg(deck_id),
	sqlc.arg(card_count),
	sqlc.arg(content),
	sqlc.arg(label)
) returning *;

-- name: SetDeckLatestVersion :one
update decks
set latest_version_id = sqlc.arg(latest_version_id),
	updated_at = coalesce(sqlc.narg(updated_at), updated_at)
where id = sqlc.arg(deck_id)
returning *;

-- name: UpdateDeckMetadata :one
update decks
set
	collection_id = sqlc.arg(collection_id),
	name = sqlc.arg(name),
	description = sqlc.arg(description),
	visibility = sqlc.arg(visibility),
	updated_at = sqlc.arg(updated_at)
where id = sqlc.arg(id)
returning *;

-- name: DeleteDeck :one
delete from decks
where id = sqlc.arg(id)
returning *;

-- name: InsertImage :one
insert into images (
	id,
	created_at,
	mimetype,
	source_name,
	source_sha512_hash,
	data,
	data_size,
	data_sha512_hash
) values (
	sqlc.arg(id),
	sqlc.arg(created_at),
	sqlc.arg(mimetype),
	sqlc.arg(source_name),
	sqlc.arg(source_sha512_hash),
	sqlc.arg(data),
	sqlc.arg(data_size),
	sqlc.arg(data_sha512_hash)
) returning *;

-- name: GetImageByHash :one
select * from images
where source_sha512_hash = sqlc.arg(sha512_hash)
	or data_sha512_hash = sqlc.arg(sha512_hash);

-- name: GetImageById :one
select * from images
where id = sqlc.arg(id);
