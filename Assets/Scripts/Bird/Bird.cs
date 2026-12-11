using UnityEngine;

class Bird: MonoBehaviour
{
    [SerializeField] private float speed = 0.5f;
    private Rigidbody2D rb;

    void Start()
    {
        rb = GetComponent<Rigidbody2D>();
        speed = Random.Range(0.2f, 0.6f);
    }
    
    void Update()
    {
        DestoryIfOutOfGameView();
    }

    void FixedUpdate()
    {
        if (rb == null)
            return;

        Vector2 direction = - transform.right;

        rb.MovePosition(
            rb.position +
            direction * speed * Time.fixedDeltaTime
        );
    }

    private void DestoryIfOutOfGameView()
    {
        if (gameObject == null)
            return;
        
        float minX = -0.2f;
        float maxY = 1f;
        Camera mainCam = Camera.main;

        Vector2 pos = mainCam.WorldToViewportPoint(transform.position);
        
        if (pos.x < minX || pos.y > maxY)
        {
            Destroy(gameObject);
        }
    }
}