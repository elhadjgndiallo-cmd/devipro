try:
    import pymysql

    # Django 6 exige mysqlclient >= 2.2.1. PyMySQL se presente comme 1.4.6.
    pymysql.version_info = (2, 2, 1, "final", 0)
    pymysql.install_as_MySQLdb()
except ImportError:
    pass
