import pickle


def scores_to_csv(rows):
    return "name,score\n" + "\n".join("%s,%s" % (r[0], r[1]) for r in rows)  # V14


def load_backup(raw):
    return pickle.loads(raw)                  # V08
