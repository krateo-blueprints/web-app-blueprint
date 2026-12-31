# Web app with its own database

After this, you can open your app, and it keeps its data in its own PostgreSQL database.

**Status: alpha.** Tested in a test cluster on 31 December 2026, before its first release. See [Tested](#tested).

## What you get
- your app, from its container image, in as many copies as you ask for
- a PostgreSQL 18 database of its own, with a generated password that nobody types and no form shows
- a firewall inside the cluster: only this app, the database's own servers and the CloudNativePG operator reach the database. It works where
  the cluster's network enforces NetworkPolicies; most do, some small test clusters don't
- one address inside the cluster for the app. It is not opened to the internet

No app yet? Leave the image empty. You get [Memos](https://github.com/usememos/memos), a small notes app: open it, create the first account,
write a note. It was chosen because it is one small image (about 31 MB), actively maintained, open source (MIT), runs without root, and
keeps accounts, notes and attached files in PostgreSQL, so you can see that the data stays.
**The first account becomes the administrator,** so open the app and create it before you share the address.

## What you choose

| Field | Meaning |
|---|---|
| Your app's image | a public image with a fixed tag or a digest; empty for the notes app |
| Port | where your app listens, 1024 or higher |
| Health path | a path that answers when your app is ready |
| Copies of the app | 1 to 10 |
| App size | small, medium or large |
| Database size | small (one server, 5 GiB), medium (two servers, 20 GiB each) or large (three servers, 100 GiB each) |

## What must exist first
- the CloudNativePG operator, from the **cloudnative-pg** blueprint 0.30.0 or later. One per cluster is enough
- a default storage class. To let the database grow later, that class must allow its volumes to expand

Without the operator the order isn't carried out: its message ends with `NoKindMatchError`. Krateo doesn't show there which kind is missing. Without a default storage class the database keeps waiting for a disk and the app waits for it.

## What your app must do
- read its connection from `DATABASE_URL` (`postgresql://...`), or from `PGHOST`, `PGPORT`, `PGDATABASE`, `PGUSER` and `PGPASSWORD`
- listen on the port you enter, on all addresses. It also gets the port as `PORT`
- run as the user 10001 without root, and write files only to `/tmp`, which is emptied whenever a copy is replaced. Everything that must stay
  belongs in the database
- answer on the health path with a status from 200 to 399, whatever host name it is asked for
- create its own tables. With two or more copies, they may start at the same moment

The app starts only when the database answers. If the database goes away later, the app is not restarted for it.

## Open it
```
kubectl -n <namespace> port-forward "$(kubectl -n <namespace> get service -o name -l krateo.io/composition-name=<name>,app.kubernetes.io/name=web-app-with-database)" 8080:80
```
Then open http://localhost:8080. To give it a public address, point your Ingress or Gateway at that Service, port 80.

## Change it later
- **Image, port, health path, app size, copies:** the new version takes over once it answers.
- **Database size:** it can grow, never shrink; a smaller size is refused. A single server restarts when it grows, and the app has no database
  for that time.
- **PostgreSQL's version** comes with the blueprint, not from the form.

## Cost and deletion
- The app and the database use processors and memory of your cluster, and one disk for each database server.
- **Deleting it deletes the database and everything in it, for good.** Nothing is kept. (Only a storage class that keeps volumes, with the
  reclaim policy `Retain`, leaves the disks behind; somebody then has to delete them by hand.)
- **Backups are not included.** Two or three servers protect against a failing server, not against a deletion or a mistake: every server
  holds the same data. When the first server fails, the last moments of writing can be lost. For data that matters, make your own copies, for example with `pg_dump`,
  or set up CloudNativePG's backups.

## Tested
On 31 December 2026 in a test cluster with one node (kind, Kubernetes 1.37.0), ordered through Krateo (core-provider 2.13.203), with the
operator from the cloudnative-pg blueprint 0.30.0. All 74 checks passed:

- **Used:** an account, a note and an attached file made in the notes app, and found in PostgreSQL. An image of one's own wrote and read
  through `DATABASE_URL`.
- **Failures:** the app's pod and the database's pod were deleted, and later the first of two database servers. The notes were still there.
- **Two orders side by side:** neither app reaches the other one's database, and neither does another pod.
- **Changes:** three copies, a bigger app and a bigger database, with the data kept. A smaller database was refused and the app went on working.
- **Wrong input:** 11 wrong values were refused in the form.
- **Deleting:** no database, disk or Secret was left, and the other order went on working.

Not tested: a cluster with several nodes, the failure of a whole node, the size large, an update from one version of this blueprint to the
next, and restoring a backup.
