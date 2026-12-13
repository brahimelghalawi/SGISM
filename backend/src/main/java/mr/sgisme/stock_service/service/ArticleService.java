package mr.sgisme.stock_service.service;

import mr.sgisme.stock_service.dto.ArticleRequest;
import mr.sgisme.stock_service.dto.ArticleResponse;

import java.util.List;

public interface ArticleService {
    List<ArticleResponse> findAll();
    ArticleResponse findById(Long id);
    ArticleResponse create(ArticleRequest request);
    ArticleResponse update(Long id, ArticleRequest request);
    void delete(Long id);
}
